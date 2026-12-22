structure Main = struct
  fun main (_,args) =
    let val _ = InsertionSort.run (tl args) in
      OS.Process.success
    end
end
