structure Main = struct
  fun main (_,args) =
    let val _ = MillerRabin.run (tl args) in
      OS.Process.success
    end
end
