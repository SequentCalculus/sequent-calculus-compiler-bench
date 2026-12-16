structure Main = struct
  fun main (_,args) =
    let val _ = AVLTree.run (tl args) in
      OS.Process.success
    end
end
