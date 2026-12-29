//! Bar charts comparing two scc versions ("old" vs. "new") from `results/scc_comparison.csv`

use clap::Parser;
use plotters::{
    prelude::*,
    style::text_anchor::{HPos, Pos, VPos},
};
use std::{error::Error, fs, path::PathBuf};

const OLD_COLOR: RGBColor = RGBColor(187, 184, 176);
const NEW_COLOR: RGBColor = RGBColor(42, 122, 213);
const MUTED: RGBColor = RGBColor(140, 140, 140);
const BACKGROUND: RGBColor = RGBColor(252, 252, 250);

const WIDTH: u32 = 1200;
const ROW_HEIGHT: u32 = 44;
const TOP: u32 = 150;
const BOTTOM: u32 = 70;
const FONT: &str = "sans-serif";
const FONT_SIZE: u32 = 16;

#[derive(Parser)]
// Lets `make compare-scc args=...` override the labels set by the Makefile
#[command(args_override_self = true)]
struct Args {
    /// CSV with columns benchmark_name,code_size_old,code_size_new,min_time_old,min_time_new
    #[arg(long, default_value = "results/scc_comparison.csv")]
    csv: PathBuf,
    #[arg(long, default_value = "results/plots")]
    out_dir: PathBuf,
    #[arg(long, default_value = "main")]
    old_label: String,
    #[arg(long, default_value = "this branch")]
    new_label: String,
    /// Prepended to the chart titles, e.g. "Flow elimination: "
    #[arg(long, default_value = "")]
    title_prefix: String,
    /// Ratios within 1 ± threshold are collapsed into one row
    #[arg(long, default_value_t = 0.02)]
    threshold: f64,
}

struct CsvRow {
    name: String,
    size_old: f64,
    size_new: f64,
    time_old: f64,
    time_new: f64,
}

#[derive(Clone, Debug, PartialEq)]
struct Entry {
    name: String,
    ratio: f64,
    muted: bool,
}

#[derive(Debug, PartialEq)]
enum Row {
    Bench(Entry),
    Hidden(usize),
    Gap,
    GeoMean(f64),
}

fn parse_csv(contents: &str) -> Result<Vec<CsvRow>, Box<dyn Error>> {
    let mut rows = vec![];
    for line in contents.lines().skip(1).filter(|l| !l.trim().is_empty()) {
        let fields: Vec<&str> = line.split(',').map(str::trim).collect();
        if fields.len() != 5 {
            return Err(format!("expected 5 columns, got: {line}").into());
        }
        rows.push(CsvRow {
            name: fields[0].to_owned(),
            size_old: fields[1].parse()?,
            size_new: fields[2].parse()?,
            time_old: fields[3].parse()?,
            time_new: fields[4].parse()?,
        });
    }
    Ok(rows)
}

fn geo_mean(ratios: impl Iterator<Item = f64>) -> f64 {
    let (sum, n) = ratios.fold((0.0, 0), |(s, n), r| (s + r.ln(), n + 1));
    (sum / n as f64).exp()
}

/// Sorts ascending by ratio, collapses the ratios within `1 ± threshold` into one row and
/// appends the geometric mean over all entries.
fn build_rows(mut entries: Vec<Entry>, threshold: f64) -> Vec<Row> {
    let geo = geo_mean(entries.iter().map(|e| e.ratio));
    entries.sort_by(|a, b| a.ratio.total_cmp(&b.ratio));

    let mut rows = vec![];
    let mut hidden = 0;
    for entry in entries {
        if (entry.ratio - 1.0).abs() <= threshold {
            if hidden == 0 {
                rows.push(Row::Hidden(0));
            }
            hidden += 1;
        } else {
            rows.push(Row::Bench(entry));
        }
    }
    if let Some(row) = rows.iter_mut().find(|r| matches!(r, Row::Hidden(_))) {
        *row = Row::Hidden(hidden);
    }
    rows.push(Row::Gap);
    rows.push(Row::GeoMean(geo));
    rows
}

struct Chart<'a> {
    file: &'a str,
    title: String,
    x_desc: String,
    footnote: String,
}

fn draw(args: &Args, chart: &Chart, entries: Vec<Entry>) -> Result<(), Box<dyn Error>> {
    let total = entries.len();
    let max_ratio = entries.iter().map(|e| e.ratio).fold(1.0, f64::max);
    let rows = build_rows(entries, args.threshold);
    let hidden = rows
        .iter()
        .find_map(|r| match r {
            Row::Hidden(n) => Some(*n),
            _ => None,
        })
        .unwrap_or(0);

    let n = rows.len();
    let height = TOP + BOTTOM + ROW_HEIGHT * n as u32;
    let label_width = rows
        .iter()
        .map(|r| match r {
            Row::Bench(e) => e.name.len(),
            _ => "geometric mean".len(),
        })
        .max()
        .unwrap_or(0) as u32
        * 9
        + 30;

    fs::create_dir_all(&args.out_dir)?;
    let path = args.out_dir.join(chart.file);
    let root = SVGBackend::new(&path, (WIDTH, height)).into_drawing_area();
    root.fill(&BACKGROUND)?;
    let (body, foot) = root.split_vertically(height - BOTTOM);

    let x_max = (max_ratio + 0.1).max(2.0);
    // row i is drawn at y = n - 1 - i, so the first row is on top
    let y_of = |i: usize| (n - 1 - i) as f64;
    let mut ctx = ChartBuilder::on(&body)
        .caption(&chart.title, (FONT, 28, FontStyle::Bold))
        .margin(20)
        .margin_left(label_width)
        .top_x_label_area_size(50)
        .build_cartesian_2d(0.0..x_max, -0.6..(n as f64 - 0.4))?;

    ctx.configure_mesh()
        .disable_y_mesh()
        .disable_y_axis()
        .x_desc(&chart.x_desc)
        .x_label_formatter(&|x| format!("{x:.2}"))
        .label_style((FONT, FONT_SIZE))
        .light_line_style(TRANSPARENT)
        .bold_line_style(RGBColor(225, 225, 225))
        .draw()?;

    let bar_rows: Vec<(usize, f64)> = rows
        .iter()
        .enumerate()
        .filter_map(|(i, r)| match r {
            Row::Bench(e) => Some((i, e.ratio)),
            Row::GeoMean(g) => Some((i, *g)),
            _ => None,
        })
        .collect();

    ctx.draw_series(bar_rows.iter().map(|&(i, _)| {
        Rectangle::new(
            [(0.0, y_of(i) + 0.03), (1.0, y_of(i) + 0.38)],
            OLD_COLOR.filled(),
        )
    }))?
    .label(&args.old_label)
    .legend(|(x, y)| Rectangle::new([(x, y - 6), (x + 20, y + 6)], OLD_COLOR.filled()));
    ctx.draw_series(bar_rows.iter().map(|&(i, r)| {
        Rectangle::new(
            [(0.0, y_of(i) - 0.38), (r, y_of(i) - 0.03)],
            NEW_COLOR.filled(),
        )
    }))?
    .label(&args.new_label)
    .legend(|(x, y)| Rectangle::new([(x, y - 6), (x + 20, y + 6)], NEW_COLOR.filled()));
    ctx.draw_series(bar_rows.iter().map(|&(i, r)| {
        Text::new(
            format!("{r:.2}"),
            (r.max(1.0) + 0.015, y_of(i) - 0.2),
            TextStyle::from((FONT, FONT_SIZE).into_font()).pos(Pos::new(HPos::Left, VPos::Center)),
        )
    }))?;
    ctx.draw_series(std::iter::once(PathElement::new(
        vec![(1.0, -0.6), (1.0, n as f64 - 0.4)],
        BLACK.stroke_width(1),
    )))?;

    // Row labels, drawn on the root area so they can sit left of the plotting area
    let left = ctx.backend_coord(&(0.0, 0.0)).0 - 10;
    let right_label = |text: &str, i: usize, style: TextStyle| -> Result<(), Box<dyn Error>> {
        let y = ctx.backend_coord(&(0.0, y_of(i))).1;
        root.draw(&Text::new(
            text.to_owned(),
            (left, y),
            style.pos(Pos::new(HPos::Right, VPos::Center)),
        ))?;
        Ok(())
    };
    let normal = (FONT, FONT_SIZE).into_font();
    for (i, row) in rows.iter().enumerate() {
        match row {
            Row::Bench(e) => {
                let color = if e.muted { MUTED } else { BLACK };
                right_label(&e.name, i, normal.color(&color))?;
            }
            Row::GeoMean(_) => right_label(
                "geometric mean",
                i,
                (FONT, FONT_SIZE, FontStyle::Bold).into(),
            )?,
            Row::Hidden(k) => {
                let pct = args.threshold * 100.0;
                let (x, y) = ctx.backend_coord(&(x_max / 2.0, y_of(i)));
                root.draw(&Text::new(
                    format!("… {k} benchmarks within ±{pct}% (not shown)"),
                    (x, y),
                    (FONT, FONT_SIZE, FontStyle::Italic)
                        .into_font()
                        .color(&MUTED)
                        .pos(Pos::new(HPos::Center, VPos::Center)),
                ))?;
            }
            Row::Gap => {
                let y = ctx.backend_coord(&(0.0, y_of(i))).1;
                let x1 = ctx.backend_coord(&(x_max, 0.0)).0;
                root.draw(&PathElement::new(
                    vec![(left - label_width as i32 + 40, y), (x1, y)],
                    RGBColor(200, 200, 200).stroke_width(1),
                ))?;
            }
        }
    }

    ctx.configure_series_labels()
        .position(SeriesLabelPosition::UpperRight)
        .background_style(BACKGROUND.mix(0.9))
        .border_style(TRANSPARENT)
        .label_font((FONT, FONT_SIZE))
        .draw()?;

    let footnote = format!(
        "{} {total} benchmarks, {hidden} within ±{}% omitted.",
        chart.footnote,
        args.threshold * 100.0
    );
    foot.draw(&Text::new(
        footnote,
        (20, 20),
        (FONT, 14).into_font().color(&RGBColor(110, 110, 110)),
    ))?;

    root.present()?;
    println!("wrote {}", path.display());
    Ok(())
}

fn main() -> Result<(), Box<dyn Error>> {
    let args = Args::parse();
    let data = parse_csv(&fs::read_to_string(&args.csv)?)?;

    let runtime = data
        .iter()
        .map(|r| Entry {
            name: r.name.clone(),
            ratio: r.time_new / r.time_old,
            muted: r.size_old == r.size_new,
        })
        .collect();
    draw(
        &args,
        &Chart {
            file: "comparison_runtime.svg",
            title: format!("{}Run time vs. {}", args.title_prefix, args.old_label),
            x_desc: format!("Run time relative to {} (lower is faster)", args.old_label),
            footnote: "Minimum of hyperfine runs. Grey names: same instruction count on both."
                .to_owned(),
        },
        runtime,
    )?;

    let size = data
        .iter()
        .map(|r| Entry {
            name: r.name.clone(),
            ratio: r.size_new / r.size_old,
            muted: false,
        })
        .collect();
    draw(
        &args,
        &Chart {
            file: "comparison_code_size.svg",
            title: format!("{}Code size vs. {}", args.title_prefix, args.old_label),
            x_desc: format!(
                "Instructions relative to {} (lower is smaller)",
                args.old_label
            ),
            footnote: "Number of generated instructions.".to_owned(),
        },
        size,
    )?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn entry(name: &str, ratio: f64) -> Entry {
        Entry {
            name: name.to_owned(),
            ratio,
            muted: false,
        }
    }

    #[test]
    fn geo_mean_of_reciprocals_is_one() {
        assert!((geo_mean([0.5, 2.0].into_iter()) - 1.0).abs() < 1e-12);
    }

    #[test]
    fn rows_sorted_and_neutral_collapsed() {
        let entries = vec![
            entry("slow", 1.5),
            entry("same1", 1.01),
            entry("fast", 0.5),
            entry("same2", 0.99),
        ];
        let rows = build_rows(entries, 0.02);
        assert_eq!(rows[0], Row::Bench(entry("fast", 0.5)));
        assert_eq!(rows[1], Row::Hidden(2));
        assert_eq!(rows[2], Row::Bench(entry("slow", 1.5)));
        assert_eq!(rows[3], Row::Gap);
        assert!(matches!(rows[4], Row::GeoMean(_)));
    }
}
