// The tak functions are marked #[inline(never)] because rustc's MIR inliner otherwise
// fails on the 100-function mutual recursion with a query cycle error (E0391).

#[inline(never)]
fn tak0(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak1(tak37(x - 1, y, z), tak11(y - 1, z, x), tak17(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak1(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak2(tak74(x - 1, y, z), tak22(y - 1, z, x), tak34(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak2(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak3(tak11(x - 1, y, z), tak33(y - 1, z, x), tak51(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak3(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak4(tak48(x - 1, y, z), tak44(y - 1, z, x), tak68(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak4(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak5(tak85(x - 1, y, z), tak55(y - 1, z, x), tak85(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak5(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak6(tak22(x - 1, y, z), tak66(y - 1, z, x), tak2(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak6(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak7(tak59(x - 1, y, z), tak77(y - 1, z, x), tak19(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak7(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak8(tak96(x - 1, y, z), tak88(y - 1, z, x), tak36(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak8(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak9(tak33(x - 1, y, z), tak99(y - 1, z, x), tak53(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak9(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak10(tak70(x - 1, y, z), tak10(y - 1, z, x), tak70(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak10(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak11(tak7(x - 1, y, z), tak21(y - 1, z, x), tak87(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak11(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak12(tak44(x - 1, y, z), tak32(y - 1, z, x), tak4(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak12(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak13(tak81(x - 1, y, z), tak43(y - 1, z, x), tak21(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak13(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak14(tak18(x - 1, y, z), tak54(y - 1, z, x), tak38(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak14(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak15(tak55(x - 1, y, z), tak65(y - 1, z, x), tak55(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak15(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak16(tak92(x - 1, y, z), tak76(y - 1, z, x), tak72(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak16(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak17(tak29(x - 1, y, z), tak87(y - 1, z, x), tak89(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak17(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak18(tak66(x - 1, y, z), tak98(y - 1, z, x), tak6(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak18(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak19(tak3(x - 1, y, z), tak9(y - 1, z, x), tak23(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak19(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak20(tak40(x - 1, y, z), tak20(y - 1, z, x), tak40(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak20(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak21(tak77(x - 1, y, z), tak31(y - 1, z, x), tak57(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak21(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak22(tak14(x - 1, y, z), tak42(y - 1, z, x), tak74(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak22(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak23(tak51(x - 1, y, z), tak53(y - 1, z, x), tak91(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak23(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak24(tak88(x - 1, y, z), tak64(y - 1, z, x), tak8(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak24(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak25(tak25(x - 1, y, z), tak75(y - 1, z, x), tak25(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak25(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak26(tak62(x - 1, y, z), tak86(y - 1, z, x), tak42(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak26(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak27(tak99(x - 1, y, z), tak97(y - 1, z, x), tak59(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak27(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak28(tak36(x - 1, y, z), tak8(y - 1, z, x), tak76(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak28(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak29(tak73(x - 1, y, z), tak19(y - 1, z, x), tak93(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak29(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak30(tak10(x - 1, y, z), tak30(y - 1, z, x), tak10(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak30(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak31(tak47(x - 1, y, z), tak41(y - 1, z, x), tak27(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak31(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak32(tak84(x - 1, y, z), tak52(y - 1, z, x), tak44(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak32(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak33(tak21(x - 1, y, z), tak63(y - 1, z, x), tak61(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak33(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak34(tak58(x - 1, y, z), tak74(y - 1, z, x), tak78(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak34(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak35(tak95(x - 1, y, z), tak85(y - 1, z, x), tak95(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak35(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak36(tak32(x - 1, y, z), tak96(y - 1, z, x), tak12(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak36(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak37(tak69(x - 1, y, z), tak7(y - 1, z, x), tak29(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak37(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak38(tak6(x - 1, y, z), tak18(y - 1, z, x), tak46(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak38(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak39(tak43(x - 1, y, z), tak29(y - 1, z, x), tak63(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak39(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak40(tak80(x - 1, y, z), tak40(y - 1, z, x), tak80(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak40(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak41(tak17(x - 1, y, z), tak51(y - 1, z, x), tak97(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak41(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak42(tak54(x - 1, y, z), tak62(y - 1, z, x), tak14(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak42(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak43(tak91(x - 1, y, z), tak73(y - 1, z, x), tak31(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak43(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak44(tak28(x - 1, y, z), tak84(y - 1, z, x), tak48(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak44(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak45(tak65(x - 1, y, z), tak95(y - 1, z, x), tak65(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak45(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak46(tak2(x - 1, y, z), tak6(y - 1, z, x), tak82(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak46(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak47(tak39(x - 1, y, z), tak17(y - 1, z, x), tak99(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak47(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak48(tak76(x - 1, y, z), tak28(y - 1, z, x), tak16(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak48(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak49(tak13(x - 1, y, z), tak39(y - 1, z, x), tak33(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak49(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak50(tak50(x - 1, y, z), tak50(y - 1, z, x), tak50(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak50(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak51(tak87(x - 1, y, z), tak61(y - 1, z, x), tak67(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak51(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak52(tak24(x - 1, y, z), tak72(y - 1, z, x), tak84(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak52(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak53(tak61(x - 1, y, z), tak83(y - 1, z, x), tak1(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak53(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak54(tak98(x - 1, y, z), tak94(y - 1, z, x), tak18(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak54(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak55(tak35(x - 1, y, z), tak5(y - 1, z, x), tak35(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak55(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak56(tak72(x - 1, y, z), tak16(y - 1, z, x), tak52(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak56(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak57(tak9(x - 1, y, z), tak27(y - 1, z, x), tak69(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak57(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak58(tak46(x - 1, y, z), tak38(y - 1, z, x), tak86(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak58(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak59(tak83(x - 1, y, z), tak49(y - 1, z, x), tak3(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak59(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak60(tak20(x - 1, y, z), tak60(y - 1, z, x), tak20(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak60(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak61(tak57(x - 1, y, z), tak71(y - 1, z, x), tak37(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak61(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak62(tak94(x - 1, y, z), tak82(y - 1, z, x), tak54(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak62(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak63(tak31(x - 1, y, z), tak93(y - 1, z, x), tak71(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak63(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak64(tak68(x - 1, y, z), tak4(y - 1, z, x), tak88(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak64(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak65(tak5(x - 1, y, z), tak15(y - 1, z, x), tak5(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak65(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak66(tak42(x - 1, y, z), tak26(y - 1, z, x), tak22(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak66(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak67(tak79(x - 1, y, z), tak37(y - 1, z, x), tak39(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak67(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak68(tak16(x - 1, y, z), tak48(y - 1, z, x), tak56(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak68(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak69(tak53(x - 1, y, z), tak59(y - 1, z, x), tak73(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak69(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak70(tak90(x - 1, y, z), tak70(y - 1, z, x), tak90(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak70(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak71(tak27(x - 1, y, z), tak81(y - 1, z, x), tak7(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak71(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak72(tak64(x - 1, y, z), tak92(y - 1, z, x), tak24(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak72(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak73(tak1(x - 1, y, z), tak3(y - 1, z, x), tak41(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak73(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak74(tak38(x - 1, y, z), tak14(y - 1, z, x), tak58(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak74(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak75(tak75(x - 1, y, z), tak25(y - 1, z, x), tak75(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak75(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak76(tak12(x - 1, y, z), tak36(y - 1, z, x), tak92(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak76(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak77(tak49(x - 1, y, z), tak47(y - 1, z, x), tak9(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak77(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak78(tak86(x - 1, y, z), tak58(y - 1, z, x), tak26(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak78(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak79(tak23(x - 1, y, z), tak69(y - 1, z, x), tak43(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak79(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak80(tak60(x - 1, y, z), tak80(y - 1, z, x), tak60(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak80(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak81(tak97(x - 1, y, z), tak91(y - 1, z, x), tak77(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak81(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak82(tak34(x - 1, y, z), tak2(y - 1, z, x), tak94(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak82(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak83(tak71(x - 1, y, z), tak13(y - 1, z, x), tak11(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak83(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak84(tak8(x - 1, y, z), tak24(y - 1, z, x), tak28(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak84(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak85(tak45(x - 1, y, z), tak35(y - 1, z, x), tak45(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak85(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak86(tak82(x - 1, y, z), tak46(y - 1, z, x), tak62(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak86(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak87(tak19(x - 1, y, z), tak57(y - 1, z, x), tak79(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak87(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak88(tak56(x - 1, y, z), tak68(y - 1, z, x), tak96(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak88(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak89(tak93(x - 1, y, z), tak79(y - 1, z, x), tak13(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak89(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak90(tak30(x - 1, y, z), tak90(y - 1, z, x), tak30(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak90(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak91(tak67(x - 1, y, z), tak1(y - 1, z, x), tak47(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak91(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak92(tak4(x - 1, y, z), tak12(y - 1, z, x), tak64(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak92(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak93(tak41(x - 1, y, z), tak23(y - 1, z, x), tak81(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak93(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak94(tak78(x - 1, y, z), tak34(y - 1, z, x), tak98(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak94(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak95(tak15(x - 1, y, z), tak45(y - 1, z, x), tak15(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak95(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak96(tak52(x - 1, y, z), tak56(y - 1, z, x), tak32(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak96(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak97(tak89(x - 1, y, z), tak67(y - 1, z, x), tak49(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak97(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak98(tak26(x - 1, y, z), tak78(y - 1, z, x), tak66(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak98(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak99(tak63(x - 1, y, z), tak89(y - 1, z, x), tak83(z - 1, x, y))
    } else {
        z
    }
}

#[inline(never)]
fn tak99(x: i64, y: i64, z: i64) -> i64 {
    if y < x {
        tak0(tak0(x - 1, y, z), tak0(y - 1, z, x), tak0(z - 1, x, y))
    } else {
        z
    }
}

fn main_loop(iters: u64, x: i64, y: i64, z: i64) {
    let res = tak0(x, y, z);
    if iters == 1 {
        println!("{res}");
    } else {
        main_loop(iters - 1, x, y, z)
    }
}

fn main() {
    let mut args = std::env::args();
    args.next();
    let iters = args
        .next()
        .expect("Missing Argument iterations")
        .parse::<u64>()
        .expect("Iterations must be a number");
    let x = args
        .next()
        .expect("Missing Argument x")
        .parse::<i64>()
        .expect("x must be a number");
    let y = args
        .next()
        .expect("Missing Argument y")
        .parse::<i64>()
        .expect("y must be a number");
    let z = args
        .next()
        .expect("Missing Argument z")
        .parse::<i64>()
        .expect("z must be a number");
    main_loop(iters, x, y, z)
}
