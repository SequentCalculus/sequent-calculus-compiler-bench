structure Main = struct
  fun main (_,args) =
    let val _ = McCarthy91.run (tl args) in
      OS.Process.success
    end
end
