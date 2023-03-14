open! Import

let num_map = ref 0
let num_iter = ref 0
let num_fold = ref 0
let num_fold_map = ref 0
let num_map_with_context = ref 0

class map =
  object
    val mutable first_time : bool = true
    inherit Ppxlib_traverse_builtins.map
    inherit Ast.map as super
    method! structure s =
      if first_time then (num_map := !num_map + 1;
      first_time <- false);
      super#structure s
  end

class iter =
  object
    val mutable first_time : bool = true
    inherit Ppxlib_traverse_builtins.iter
    inherit Ast.iter
    as super
    method! structure s =
      if first_time then (num_iter := !num_iter + 1;
      first_time <- false);
      super#structure s
  end

class ['acc] fold =
  object
    val mutable first_time : bool = true
    inherit ['acc] Ppxlib_traverse_builtins.fold
    inherit ['acc] Ast.fold
    as super
    method! structure a s =
      if first_time then (num_fold := !num_fold + 1;
      first_time <- false);
      super#structure a s
  end

class ['acc] fold_map =
  object
    val mutable first_time : bool = true
    inherit ['acc] Ppxlib_traverse_builtins.fold_map
    inherit ['acc] Ast.fold_map
    as super
    method! structure a s =
      if first_time then (num_fold_map := !num_fold_map + 1;
      first_time <- false);
      super#structure a s
  end

class ['ctx] map_with_context =
  object
    val mutable first_time : bool = true
    inherit ['ctx] Ppxlib_traverse_builtins.map_with_context
    inherit ['ctx] Ast.map_with_context
    as super
    method! structure c s =
      if first_time then (num_map_with_context := !num_map_with_context + 1;
      first_time <- false);
      super#structure c s 
  end

class virtual ['res] lift =
  object
    inherit ['res] Ppxlib_traverse_builtins.lift
    inherit ['res] Ast.lift
  end
