structure Main = struct
  fun main (_,args) =
    let val _ = Josephus.run (tl args) in
      OS.Process.success
    end
end
