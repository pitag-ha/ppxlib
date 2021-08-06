(**************************************************************************)
(*                                                                        *)
(*                         OCaml Migrate Parsetree                        *)
(*                                                                        *)
(*                             Frédéric Bour                              *)
(*                   Jérémie Dimino, Jane Street Europe                   *)
(*                                                                        *)
(*   Copyright 2017 Institut National de Recherche en Informatique et     *)
(*     en Automatique (INRIA).                                            *)
(*                                                                        *)
(*   All rights reserved.  This file is distributed under the terms of    *)
(*   the GNU Lesser General Public License version 2.1, with the          *)
(*   special exception on linking described in the file LICENSE.          *)
(*                                                                        *)
(**************************************************************************)

(* BEGIN of BLACK MAGIC *)
(*$ open Ast_cinaps_helpers $*)

type _ witnesses = ..

type _ migration = ..
type _ migration += Undefined : _ migration

type 'a migration_info = {
  mutable next_version : 'a migration;
  mutable previous_version : 'a migration;
}

(** Abstract view of a version of an OCaml Ast *)
module type Ast = sig
  (*$ foreach_module (fun m types ->
      printf "  module %s : sig\n" m;
      List.iter types ~f:(printf "    type %s\n");
      printf "  end\n"
    )
  *)
  module Parsetree : sig
    type structure
    type signature
    type toplevel_phrase
    type core_type
    type expression
    type pattern
    type case
    type type_declaration
    type type_extension
    type extension_constructor
  end
(*$*)
  module Config : sig
    val ast_impl_magic_number : string
    val ast_intf_magic_number : string
  end
end

(* Shortcuts for talking about ast types outside of the module language *)

type 'a _types = 'a constraint 'a
  = <
    (*$ foreach_type (fun _ s -> printf "    %-21s : _;\n" s) *)
    structure             : _;
    signature             : _;
    toplevel_phrase       : _;
    core_type             : _;
    expression            : _;
    pattern               : _;
    case                  : _;
    type_declaration      : _;
    type_extension        : _;
    extension_constructor : _;
(*$*)
  >
;;

(*$ foreach_type (fun _ s ->
    printf "type 'a get_%s =\n" s;
    printf "  'x constraint 'a _types = < %s : 'x; .. >\n" s
  ) *)
type 'a get_structure =
  'x constraint 'a _types = < structure : 'x; .. >
type 'a get_signature =
  'x constraint 'a _types = < signature : 'x; .. >
type 'a get_toplevel_phrase =
  'x constraint 'a _types = < toplevel_phrase : 'x; .. >
type 'a get_core_type =
  'x constraint 'a _types = < core_type : 'x; .. >
type 'a get_expression =
  'x constraint 'a _types = < expression : 'x; .. >
type 'a get_pattern =
  'x constraint 'a _types = < pattern : 'x; .. >
type 'a get_case =
  'x constraint 'a _types = < case : 'x; .. >
type 'a get_type_declaration =
  'x constraint 'a _types = < type_declaration : 'x; .. >
type 'a get_type_extension =
  'x constraint 'a _types = < type_extension : 'x; .. >
type 'a get_extension_constructor =
  'x constraint 'a _types = < extension_constructor : 'x; .. >
(*$*)

module type OCaml_version = sig
  module Ast : Ast
  val version : int
  val string_version : string
  type types = <
    (*$ foreach_type (fun m s -> printf "    %-21s : Ast.%s.%s;\n" s m s)*)
    structure             : Ast.Parsetree.structure;
    signature             : Ast.Parsetree.signature;
    toplevel_phrase       : Ast.Parsetree.toplevel_phrase;
    core_type             : Ast.Parsetree.core_type;
    expression            : Ast.Parsetree.expression;
    pattern               : Ast.Parsetree.pattern;
    case                  : Ast.Parsetree.case;
    type_declaration      : Ast.Parsetree.type_declaration;
    type_extension        : Ast.Parsetree.type_extension;
    extension_constructor : Ast.Parsetree.extension_constructor;
(*$*)
  > _types
  type _ witnesses += Version : types witnesses
  val migration_info : types migration_info
end

module Make_witness(Ast : Ast) =
struct
  type types = <
    (*$ foreach_type (fun m s -> printf "    %-21s : Ast.%s.%s;\n" s m s)*)
    structure             : Ast.Parsetree.structure;
    signature             : Ast.Parsetree.signature;
    toplevel_phrase       : Ast.Parsetree.toplevel_phrase;
    core_type             : Ast.Parsetree.core_type;
    expression            : Ast.Parsetree.expression;
    pattern               : Ast.Parsetree.pattern;
    case                  : Ast.Parsetree.case;
    type_declaration      : Ast.Parsetree.type_declaration;
    type_extension        : Ast.Parsetree.type_extension;
    extension_constructor : Ast.Parsetree.extension_constructor;
(*$*)
  > _types
  type _ witnesses += Version : types witnesses
  let migration_info : types migration_info =
    { next_version = Undefined; previous_version = Undefined }
end

type 'types ocaml_version =
  (module OCaml_version
    (*$ let sep = with_then_and () in
      foreach_type (fun m s ->
          printf "    %t type Ast.%s.%s = 'types get_%s\n" sep m s s) *)
    with type Ast.Parsetree.structure = 'types get_structure
     and type Ast.Parsetree.signature = 'types get_signature
     and type Ast.Parsetree.toplevel_phrase = 'types get_toplevel_phrase
     and type Ast.Parsetree.core_type = 'types get_core_type
     and type Ast.Parsetree.expression = 'types get_expression
     and type Ast.Parsetree.pattern = 'types get_pattern
     and type Ast.Parsetree.case = 'types get_case
     and type Ast.Parsetree.type_declaration = 'types get_type_declaration
     and type Ast.Parsetree.type_extension = 'types get_type_extension
     and type Ast.Parsetree.extension_constructor = 'types get_extension_constructor
(*$*)
  )

type ('from, 'to_) migration_functions = {
  (*$ foreach_type (fun _ s ->
      printf "  copy_%s: 'from get_%s -> 'to_ get_%s;\n" s s s) *)
  copy_structure: 'from get_structure -> 'to_ get_structure;
  copy_signature: 'from get_signature -> 'to_ get_signature;
  copy_toplevel_phrase: 'from get_toplevel_phrase -> 'to_ get_toplevel_phrase;
  copy_core_type: 'from get_core_type -> 'to_ get_core_type;
  copy_expression: 'from get_expression -> 'to_ get_expression;
  copy_pattern: 'from get_pattern -> 'to_ get_pattern;
  copy_case: 'from get_case -> 'to_ get_case;
  copy_type_declaration: 'from get_type_declaration -> 'to_ get_type_declaration;
  copy_type_extension: 'from get_type_extension -> 'to_ get_type_extension;
  copy_extension_constructor: 'from get_extension_constructor -> 'to_ get_extension_constructor;
(*$*)
}

let id x = x
let migration_identity : ('a, 'a) migration_functions = {
  (*$ foreach_type (fun _ s -> printf "  copy_%s = id;\n" s) *)
  copy_structure = id;
  copy_signature = id;
  copy_toplevel_phrase = id;
  copy_core_type = id;
  copy_expression = id;
  copy_pattern = id;
  copy_case = id;
  copy_type_declaration = id;
  copy_type_extension = id;
  copy_extension_constructor = id;
(*$*)
}

let compose f g x = f (g x)
let migration_compose (ab : ('a, 'b) migration_functions) (bc : ('b, 'c) migration_functions) : ('a, 'c) migration_functions = {
  (*$ foreach_type (fun _ s ->
      printf "  copy_%-21s = compose bc.copy_%-21s ab.copy_%s;\n" s s s) *)
  copy_structure             = compose bc.copy_structure             ab.copy_structure;
  copy_signature             = compose bc.copy_signature             ab.copy_signature;
  copy_toplevel_phrase       = compose bc.copy_toplevel_phrase       ab.copy_toplevel_phrase;
  copy_core_type             = compose bc.copy_core_type             ab.copy_core_type;
  copy_expression            = compose bc.copy_expression            ab.copy_expression;
  copy_pattern               = compose bc.copy_pattern               ab.copy_pattern;
  copy_case                  = compose bc.copy_case                  ab.copy_case;
  copy_type_declaration      = compose bc.copy_type_declaration      ab.copy_type_declaration;
  copy_type_extension        = compose bc.copy_type_extension        ab.copy_type_extension;
  copy_extension_constructor = compose bc.copy_extension_constructor ab.copy_extension_constructor;
(*$*)
}

type _ migration += Migration : 'from ocaml_version * ('from, 'to_) migration_functions * 'to_ ocaml_version -> 'from migration

module type Migrate_module = sig
  module From : Ast
  module To : Ast
  (*$ foreach_type (fun m s ->
      printf "  val copy_%-21s: From.%s.%s -> To.%s.%s\n" s m s m s) *)
  val copy_structure            : From.Parsetree.structure -> To.Parsetree.structure
  val copy_signature            : From.Parsetree.signature -> To.Parsetree.signature
  val copy_toplevel_phrase      : From.Parsetree.toplevel_phrase -> To.Parsetree.toplevel_phrase
  val copy_core_type            : From.Parsetree.core_type -> To.Parsetree.core_type
  val copy_expression           : From.Parsetree.expression -> To.Parsetree.expression
  val copy_pattern              : From.Parsetree.pattern -> To.Parsetree.pattern
  val copy_case                 : From.Parsetree.case -> To.Parsetree.case
  val copy_type_declaration     : From.Parsetree.type_declaration -> To.Parsetree.type_declaration
  val copy_type_extension       : From.Parsetree.type_extension -> To.Parsetree.type_extension
  val copy_extension_constructor: From.Parsetree.extension_constructor -> To.Parsetree.extension_constructor
(*$*)
end

module Migration_functions
    (A : OCaml_version) (B : OCaml_version)
    (A_to_B : Migrate_module with module From = A.Ast and module To = B.Ast)
=
struct
  let migration_functions : (A.types, B.types) migration_functions =
    let open A_to_B in
    {
      (*$ foreach_type (fun _ s -> printf "      copy_%s;\n" s) *)
      copy_structure;
      copy_signature;
      copy_toplevel_phrase;
      copy_core_type;
      copy_expression;
      copy_pattern;
      copy_case;
      copy_type_declaration;
      copy_type_extension;
      copy_extension_constructor;
(*$*)
    }
end

module Register_migration (A : OCaml_version) (B : OCaml_version)
    (A_to_B : Migrate_module with module From = A.Ast and module To = B.Ast)
    (B_to_A : Migrate_module with module From = B.Ast and module To = A.Ast)
=
struct
  let () = (
    let is_undefined : type a. a migration -> bool = function
      | Undefined -> true
      | _ -> false
    in
    assert (A.version < B.version);
    assert (is_undefined A.migration_info.next_version);
    assert (is_undefined B.migration_info.previous_version);
    let module A_to_B_fun = Migration_functions(A)(B)(A_to_B) in
    let module B_to_A_fun = Migration_functions(B)(A)(B_to_A) in
    A.migration_info.next_version <-
      Migration ((module A), A_to_B_fun.migration_functions, (module B));
    B.migration_info.previous_version <-
      Migration ((module B), B_to_A_fun.migration_functions, (module A));
  )
end

(*$ foreach_version (fun n version ->
    printf "module OCaml_%d = struct\n" n;
    printf "  module Ast = Astlib.Ast_%d\n" n;
    printf "  include Make_witness(Astlib.Ast_%d)\n" n;
    printf "  let version = %d\n" n;
    printf "  let string_version = %S\n" version;
    printf "end\n";
    printf "let ocaml_%d : OCaml_%d.types ocaml_version = (module OCaml_%d)\n"
      n n n;
  )
*)
module OCaml_402 = struct
  module Ast = Astlib.Ast_402
  include Make_witness(Astlib.Ast_402)
  let version = 402
  let string_version = "4.02"
end
let ocaml_402 : OCaml_402.types ocaml_version = (module OCaml_402)
module OCaml_403 = struct
  module Ast = Astlib.Ast_403
  include Make_witness(Astlib.Ast_403)
  let version = 403
  let string_version = "4.03"
end
let ocaml_403 : OCaml_403.types ocaml_version = (module OCaml_403)
module OCaml_404 = struct
  module Ast = Astlib.Ast_404
  include Make_witness(Astlib.Ast_404)
  let version = 404
  let string_version = "4.04"
end
let ocaml_404 : OCaml_404.types ocaml_version = (module OCaml_404)
module OCaml_405 = struct
  module Ast = Astlib.Ast_405
  include Make_witness(Astlib.Ast_405)
  let version = 405
  let string_version = "4.05"
end
let ocaml_405 : OCaml_405.types ocaml_version = (module OCaml_405)
module OCaml_406 = struct
  module Ast = Astlib.Ast_406
  include Make_witness(Astlib.Ast_406)
  let version = 406
  let string_version = "4.06"
end
let ocaml_406 : OCaml_406.types ocaml_version = (module OCaml_406)
module OCaml_407 = struct
  module Ast = Astlib.Ast_407
  include Make_witness(Astlib.Ast_407)
  let version = 407
  let string_version = "4.07"
end
let ocaml_407 : OCaml_407.types ocaml_version = (module OCaml_407)
module OCaml_408 = struct
  module Ast = Astlib.Ast_408
  include Make_witness(Astlib.Ast_408)
  let version = 408
  let string_version = "4.08"
end
let ocaml_408 : OCaml_408.types ocaml_version = (module OCaml_408)
module OCaml_409 = struct
  module Ast = Astlib.Ast_409
  include Make_witness(Astlib.Ast_409)
  let version = 409
  let string_version = "4.09"
end
let ocaml_409 : OCaml_409.types ocaml_version = (module OCaml_409)
module OCaml_410 = struct
  module Ast = Astlib.Ast_410
  include Make_witness(Astlib.Ast_410)
  let version = 410
  let string_version = "4.10"
end
let ocaml_410 : OCaml_410.types ocaml_version = (module OCaml_410)
module OCaml_411 = struct
  module Ast = Astlib.Ast_411
  include Make_witness(Astlib.Ast_411)
  let version = 411
  let string_version = "4.11"
end
let ocaml_411 : OCaml_411.types ocaml_version = (module OCaml_411)
module OCaml_412 = struct
  module Ast = Astlib.Ast_412
  include Make_witness(Astlib.Ast_412)
  let version = 412
  let string_version = "4.12"
end
let ocaml_412 : OCaml_412.types ocaml_version = (module OCaml_412)
(*$*)

let all_versions : (module OCaml_version) list = [
  (*$foreach_version (fun n _ ->
      printf "(module OCaml_%d : OCaml_version);\n" n)*)
(module OCaml_402 : OCaml_version);
(module OCaml_403 : OCaml_version);
(module OCaml_404 : OCaml_version);
(module OCaml_405 : OCaml_version);
(module OCaml_406 : OCaml_version);
(module OCaml_407 : OCaml_version);
(module OCaml_408 : OCaml_version);
(module OCaml_409 : OCaml_version);
(module OCaml_410 : OCaml_version);
(module OCaml_411 : OCaml_version);
(module OCaml_412 : OCaml_version);
(*$*)
]

(*$foreach_version_pair (fun a b ->
    printf "include Register_migration(OCaml_%d)(OCaml_%d)\n" a b;
    printf "    (Astlib.Migrate_%d_%d)(Astlib.Migrate_%d_%d)\n" a b b a
  )
*)
include Register_migration(OCaml_402)(OCaml_403)
    (Astlib.Migrate_402_403)(Astlib.Migrate_403_402)
include Register_migration(OCaml_403)(OCaml_404)
    (Astlib.Migrate_403_404)(Astlib.Migrate_404_403)
include Register_migration(OCaml_404)(OCaml_405)
    (Astlib.Migrate_404_405)(Astlib.Migrate_405_404)
include Register_migration(OCaml_405)(OCaml_406)
    (Astlib.Migrate_405_406)(Astlib.Migrate_406_405)
include Register_migration(OCaml_406)(OCaml_407)
    (Astlib.Migrate_406_407)(Astlib.Migrate_407_406)
include Register_migration(OCaml_407)(OCaml_408)
    (Astlib.Migrate_407_408)(Astlib.Migrate_408_407)
include Register_migration(OCaml_408)(OCaml_409)
    (Astlib.Migrate_408_409)(Astlib.Migrate_409_408)
include Register_migration(OCaml_409)(OCaml_410)
    (Astlib.Migrate_409_410)(Astlib.Migrate_410_409)
include Register_migration(OCaml_410)(OCaml_411)
    (Astlib.Migrate_410_411)(Astlib.Migrate_411_410)
include Register_migration(OCaml_411)(OCaml_412)
    (Astlib.Migrate_411_412)(Astlib.Migrate_412_411)
(*$*)

module OCaml_current = OCaml_OCAML_VERSION

module Find_version = struct
  type t = Impl of (module OCaml_version) | Intf of (module OCaml_version) | Unknown

  let from_magic magic =
    let rec loop = function
      | [] -> Unknown
      | (module Version : OCaml_version) :: tail ->
          if Version.Ast.Config.ast_impl_magic_number = magic then
            Impl (module Version)
          else if Version.Ast.Config.ast_intf_magic_number = magic then
            Intf (module Version)
          else
            loop tail
    in
    loop all_versions
end

type _ concrete_ocaml_version =
  | O_410 : OCaml_410.types concrete_ocaml_version
  | O_411 : OCaml_411.types concrete_ocaml_version
  | O_412 : OCaml_412.types concrete_ocaml_version

type ('a, 'b) eq =
  | Refl : ('a, 'a) eq

let same_version : type a b. a concrete_ocaml_version * b concrete_ocaml_version -> (a, b) eq option =
  function
  | O_410  , O_410 -> Some Refl
  | O_411  , O_411 -> Some Refl
  | O_412  , O_412 -> Some Refl
  | (O_410 | O_411 | O_412), _ -> None


  type _ concrete_ocaml_version_definition =
  | OCaml_definition : {
      current : 'a concrete_ocaml_version;
      version : int;
      ast :
        (module Ast
           with type Parsetree.structure = 'a get_structure
            and type Parsetree.signature = 'a get_signature
            and type Parsetree.toplevel_phrase = 'a get_toplevel_phrase
            and type Parsetree.core_type = 'a get_core_type
            and type Parsetree.expression = 'a get_expression
            and type Parsetree.pattern = 'a get_pattern
            and type Parsetree.case = 'a get_case
            and type Parsetree.type_declaration = 'a get_type_declaration
            and type Parsetree.type_extension = 'a get_type_extension
            and type Parsetree.extension_constructor = 'a
                                                       get_extension_constructor);
      previous :
        ('previous concrete_ocaml_version * ('a, 'previous) migration_functions)
        option;
      next :
        ('next concrete_ocaml_version * ('a, 'next) migration_functions) option;
    }
      -> 'a concrete_ocaml_version_definition

let define : type a. a concrete_ocaml_version -> a concrete_ocaml_version_definition =
  function
    | O_410 -> let module A_to_B_fun = Migration_functions(OCaml_410)(OCaml_411)(Astlib.Migrate_410_411) in
               OCaml_definition { current = O_410; version = 410; ast = (module OCaml_410.Ast); previous = None; next = Some (O_411, A_to_B_fun.migration_functions) }
    | O_411 -> let module A_to_B_fun = Migration_functions(OCaml_411)(OCaml_412)(Astlib.Migrate_411_412) in
               let module B_to_A_fun = Migration_functions(OCaml_411)(OCaml_410)(Astlib.Migrate_411_410) in
               OCaml_definition { current = O_411; version = 411; ast = (module OCaml_411.Ast); previous = Some (O_410, B_to_A_fun.migration_functions); next = Some (O_412, A_to_B_fun.migration_functions) }
    | O_412 -> let module B_to_A_fun = Migration_functions(OCaml_412)(OCaml_411)(Astlib.Migrate_412_411) in
               OCaml_definition { current = O_412; version = 412; ast = (module OCaml_412.Ast); previous = Some (O_411, B_to_A_fun.migration_functions); next = None }

type 'from immediate_migration_original =
  | No_migration : 'from immediate_migration_original
  | Immediate_migration
    :  ('from, 'to_) migration_functions * 'to_ ocaml_version
      -> 'from immediate_migration_original

let immediate_migration_original
    (*$ foreach_type (fun _ s -> printf "    (type %s)\n" s) *)
    (type structure)
    (type signature)
    (type toplevel_phrase)
    (type core_type)
    (type expression)
    (type pattern)
    (type case)
    (type type_declaration)
    (type type_extension)
    (type extension_constructor)
(*$*)
    ((module A) : <
     (*$ foreach_type (fun _ s -> printf  "     %-21s : %s;\n" s s) *)
     structure             : structure;
     signature             : signature;
     toplevel_phrase       : toplevel_phrase;
     core_type             : core_type;
     expression            : expression;
     pattern               : pattern;
     case                  : case;
     type_declaration      : type_declaration;
     type_extension        : type_extension;
     extension_constructor : extension_constructor;
(*$*)
     > ocaml_version)
    direction
  =
  (* let ast_with_migration_info =  *)
  let version = match direction with
    | `Next -> A.migration_info.next_version
    | `Previous -> A.migration_info.previous_version
  in
  match version with
  | Undefined -> No_migration
  | Migration (_, funs, to_) -> Immediate_migration (funs, to_)
  | _ -> assert false

let migrate
    (*$ foreach_type (fun _ s -> printf "    (type %s1) (type %s2)\n" s s) *)
    (type structure1) (type structure2)
    (type signature1) (type signature2)
    (type toplevel_phrase1) (type toplevel_phrase2)
    (type core_type1) (type core_type2)
    (type expression1) (type expression2)
    (type pattern1) (type pattern2)
    (type case1) (type case2)
    (type type_declaration1) (type type_declaration2)
    (type type_extension1) (type type_extension2)
    (type extension_constructor1) (type extension_constructor2)
(*$*)
    ((module A) : <
     (*$ foreach_type (fun _ s -> printf "     %-21s : %s1;\n" s s) *)
     structure             : structure1;
     signature             : signature1;
     toplevel_phrase       : toplevel_phrase1;
     core_type             : core_type1;
     expression            : expression1;
     pattern               : pattern1;
     case                  : case1;
     type_declaration      : type_declaration1;
     type_extension        : type_extension1;
     extension_constructor : extension_constructor1;
(*$*)
     > ocaml_version)
    ((module B) : <
     (*$ foreach_type (fun _ s -> printf "     %-21s : %s2;\n" s s) *)
     structure             : structure2;
     signature             : signature2;
     toplevel_phrase       : toplevel_phrase2;
     core_type             : core_type2;
     expression            : expression2;
     pattern               : pattern2;
     case                  : case2;
     type_declaration      : type_declaration2;
     type_extension        : type_extension2;
     extension_constructor : extension_constructor2;
(*$*)
     > ocaml_version)
  : (A.types, B.types) migration_functions
  =
  match A.Version with
  | B.Version -> migration_identity
  | _ ->
    let direction = if A.version < B.version then `Next else `Previous in
    let rec migrate (m : A.types immediate_migration_original) : (A.types, B.types) migration_functions =
      match m with
      | No_migration -> assert false
      | Immediate_migration (f, (module To)) ->
        match To.Version with
        | B.Version -> f
        | _ ->
          match immediate_migration_original (module To) direction with
          | No_migration -> assert false
          | Immediate_migration (g, to2) ->
            migrate (Immediate_migration (migration_compose f g, to2))
    in
    migrate (immediate_migration_original (module A) direction)

module Convert (A : OCaml_version) (B : OCaml_version) = struct
  let {
    (*$ foreach_type (fun _ s -> printf "    copy_%s;\n" s) *)
    copy_structure;
    copy_signature;
    copy_toplevel_phrase;
    copy_core_type;
    copy_expression;
    copy_pattern;
    copy_case;
    copy_type_declaration;
    copy_type_extension;
    copy_extension_constructor;
(*$*)
  } : (A.types, B.types) migration_functions =
    migrate (module A) (module B)
end

let convert :
    type structure1 structure2 signature1 signature2 toplevel_phrase1 toplevel_phrase2 core_type1 core_type2 expression1 expression2 pattern1 pattern2 case1 case2 type_declaration1 type_declaration2 type_extension1 type_extension2 extension_constructor1 extension_constructor2.
    < structure : structure1
    ; signature : signature1
    ; toplevel_phrase : toplevel_phrase1
    ; core_type : core_type1
    ; expression : expression1
    ; pattern : pattern1
    ; case : case1
    ; type_declaration : type_declaration1
    ; type_extension : type_extension1
    ; extension_constructor : extension_constructor1 >
    _types
    concrete_ocaml_version ->
    < structure : structure2
    ; signature : signature2
    ; toplevel_phrase : toplevel_phrase2
    ; core_type : core_type2
    ; expression : expression2
    ; pattern : pattern2
    ; case : case2
    ; type_declaration : type_declaration2
    ; type_extension : type_extension2
    ; extension_constructor : extension_constructor2 >
    _types
    concrete_ocaml_version ->
    ( < structure : structure1
      ; signature : signature1
      ; toplevel_phrase : toplevel_phrase1
      ; core_type : core_type1
      ; expression : expression1
      ; pattern : pattern1
      ; case : case1
      ; type_declaration : type_declaration1
      ; type_extension : type_extension1
      ; extension_constructor : extension_constructor1 >
      _types,
      < structure : structure2
      ; signature : signature2
      ; toplevel_phrase : toplevel_phrase2
      ; core_type : core_type2
      ; expression : expression2
      ; pattern : pattern2
      ; case : case2
      ; type_declaration : type_declaration2
      ; type_extension : type_extension2
      ; extension_constructor : extension_constructor2 >
      _types )
    migration_functions =
 fun origin target ->
  let ( (module Ast_origin : Ast
          with type Parsetree.structure = structure1
           and type Parsetree.signature = signature1
           and type Parsetree.toplevel_phrase = toplevel_phrase1
           and type Parsetree.core_type = core_type1
           and type Parsetree.expression = expression1
           and type Parsetree.pattern = pattern1
           and type Parsetree.case = case1
           and type Parsetree.type_declaration = type_declaration1
           and type Parsetree.type_extension = type_extension1
           and type Parsetree.extension_constructor = extension_constructor1),
        origin_version ) =
    match define origin with OCaml_definition info -> (info.ast, info.version)
  in
  let ( (module Ast_target : Ast
          with type Parsetree.structure = structure2
           and type Parsetree.signature = signature2
           and type Parsetree.toplevel_phrase = toplevel_phrase2
           and type Parsetree.core_type = core_type2
           and type Parsetree.expression = expression2
           and type Parsetree.pattern = pattern2
           and type Parsetree.case = case2
           and type Parsetree.type_declaration = type_declaration2
           and type Parsetree.type_extension = type_extension2
           and type Parsetree.extension_constructor = extension_constructor2),
        target_version ) =
    match define target with OCaml_definition info -> (info.ast, info.version)
  in
  let migration_direction =
    if origin_version < target_version then `Upwards else `Downwards
  in
  let rec migrate :
      type signature_n structure_n toplevel_phrase_n core_type_n expression_n pattern_n case_n type_declaration_n type_extension_n extension_constructor_n.
      < structure : structure_n
      ; signature : signature_n
      ; toplevel_phrase : toplevel_phrase_n
      ; core_type : core_type_n
      ; expression : expression_n
      ; pattern : pattern_n
      ; case : case_n
      ; type_declaration : type_declaration_n
      ; type_extension : type_extension_n
      ; extension_constructor : extension_constructor_n >
      _types
      concrete_ocaml_version ->
      ( < structure : Ast_origin.Parsetree.structure
        ; signature : Ast_origin.Parsetree.signature
        ; toplevel_phrase : Ast_origin.Parsetree.toplevel_phrase
        ; core_type : Ast_origin.Parsetree.core_type
        ; expression : Ast_origin.Parsetree.expression
        ; pattern : Ast_origin.Parsetree.pattern
        ; case : Ast_origin.Parsetree.case
        ; type_declaration : Ast_origin.Parsetree.type_declaration
        ; type_extension : Ast_origin.Parsetree.type_extension
        ; extension_constructor : Ast_origin.Parsetree.extension_constructor >
        _types,
        < structure : structure_n
        ; signature : signature_n
        ; toplevel_phrase : toplevel_phrase_n
        ; core_type : core_type_n
        ; expression : expression_n
        ; pattern : pattern_n
        ; case : case_n
        ; type_declaration : type_declaration_n
        ; type_extension : type_extension_n
        ; extension_constructor : extension_constructor_n >
        _types )
      migration_functions ->
      ( < structure : Ast_origin.Parsetree.structure
        ; signature : Ast_origin.Parsetree.signature
        ; toplevel_phrase : Ast_origin.Parsetree.toplevel_phrase
        ; core_type : Ast_origin.Parsetree.core_type
        ; expression : Ast_origin.Parsetree.expression
        ; pattern : Ast_origin.Parsetree.pattern
        ; case : Ast_origin.Parsetree.case
        ; type_declaration : Ast_origin.Parsetree.type_declaration
        ; type_extension : Ast_origin.Parsetree.type_extension
        ; extension_constructor : Ast_origin.Parsetree.extension_constructor >
        _types,
        < structure : Ast_target.Parsetree.structure
        ; signature : Ast_target.Parsetree.signature
        ; toplevel_phrase : Ast_target.Parsetree.toplevel_phrase
        ; core_type : Ast_target.Parsetree.core_type
        ; expression : Ast_target.Parsetree.expression
        ; pattern : Ast_target.Parsetree.pattern
        ; case : Ast_target.Parsetree.case
        ; type_declaration : Ast_target.Parsetree.type_declaration
        ; type_extension : Ast_target.Parsetree.type_extension
        ; extension_constructor : Ast_target.Parsetree.extension_constructor >
        _types )
      migration_functions =
   fun version_n migration_till_n ->
    match same_version (version_n, target) with
    | Some Refl -> migration_till_n
    | None -> (
        match (migration_direction, define version_n) with
        | `Upwards, OCaml_definition info -> (
            match info.next with
            | Some (version_n_plus_one, migration_n_to_n_plus_1) ->
                let migration_till_n_plus_1 =
                  migration_compose migration_till_n migration_n_to_n_plus_1
                in
                migrate version_n_plus_one migration_till_n_plus_1
            | None -> assert false)
        | `Downwards, OCaml_definition info -> (
            match info.previous with
            | Some (version_n_minus_one, migration_n_to_n_minus_1) ->
                let migration_till_n_minus_1 =
                  migration_compose migration_till_n migration_n_to_n_minus_1
                in
                migrate version_n_minus_one migration_till_n_minus_1
            | None -> assert false))
  in
  migrate origin migration_identity

