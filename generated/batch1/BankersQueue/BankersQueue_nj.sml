structure Main = struct
  fun main (_,args) =
    let val _ = BankersQueue.run (tl args) in
      OS.Process.success
    end
end
