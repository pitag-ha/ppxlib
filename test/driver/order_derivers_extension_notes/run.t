The deriver `[@@deriving forgetful]` can be attached to type declarations

  $ ./driver.exe -impl - << EOF
  > type t = float [@@deriving forgetful]
  > EOF
  in deriver
  type t = float[@@deriving forgetful]
  include struct let _ = fun (_ : t) -> () end[@@ocaml.doc "@inline"][@@merlin.hide
                                                                      ]

And `[%%faked_ppx_import]` injects a type declaration

  $ ./driver.exe -impl - << EOF
  > [%%faked_ppx_import type t = string]
  > EOF
  in extension point
  type t = string

But using `[%%faked_ppx_import]` and `[@@deriving forgetful]` together fails
( `forgetful` can only be attached to a type declaration, not to any structure item
such as an extension node)

  $ ./driver.exe -impl - << EOF
  > [%%faked_ppx_import type t = string] [@@deriving forgetful]
  > EOF
  in extension point
  File "-", line 1, characters 40-58:
  Error: Attributes not allowed here
  [1]

Packing the deriver into the payload works though

  $ ./driver.exe -impl - << EOF
  > [%%faked_ppx_import type t = string [@@deriving forgetful]]
  > EOF
  in extension point
  in deriver
  type t = string[@@deriving forgetful]
  include struct let _ = fun (_ : t) -> () end[@@ocaml.doc "@inline"][@@merlin.hide
                                                                      ]

Or, same thing with different syntax:

  $ ./driver.exe -impl - << EOF
  > type%faked_ppx_import t = string [@@deriving forgetful]
  > EOF
  in extension point
  in deriver
  type t = string[@@deriving forgetful]
  include struct let _ = fun (_ : t) -> () end[@@ocaml.doc "@inline"][@@merlin.hide
                                                                      ]
Same in interfaces

  $ ./driver.exe -intf - << EOF
  > type%faked_ppx_import t = string [@@deriving forgetful_intf]
  > EOF
  in extension point
  in deriver
  type t = string[@@deriving forgetful_intf]
  include sig [@@@ocaml.warning "-32"] end[@@ocaml.doc "@inline"][@@merlin.hide
                                                                   ]
