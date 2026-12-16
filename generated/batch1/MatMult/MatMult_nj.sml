structure Main = struct
  fun main (_,args) =
    let val _ = MatMult.run (tl args) in
      OS.Process.success
    end
end
