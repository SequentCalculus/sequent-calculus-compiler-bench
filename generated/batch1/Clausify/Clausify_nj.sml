structure Main = struct
  fun main (_,args) =
    let val _ = Clausify.run (tl args) in
      OS.Process.success
    end
end
