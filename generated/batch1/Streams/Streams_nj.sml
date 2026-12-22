structure Main = struct
  fun main (_,args) =
    let val _ = Streams.run (tl args) in
      OS.Process.success
    end
end
