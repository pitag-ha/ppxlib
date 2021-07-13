open Ppxlib

let forgetful_impl =
  Deriving.add "forgetful"
    ~str_type_decl:(Deriving.Generator.make_noarg
                      (fun ~loc:_ ~path:_ _ -> let _ = print_endline "in deriver" in []))

let forgetful_intf =
  Deriving.add "forgetful_intf"
    ~sig_type_decl:(Deriving.Generator.make_noarg
                      (fun ~loc:_ ~path:_ _ -> let _ = print_endline "in deriver" in []))

let impl_rule =
  let expand ~loc ~path:_ type_decl =
    let _ = print_endline "in extension point" in
    {pstr_desc = Pstr_type (Recursive, type_decl); pstr_loc = loc }
  in
  Extension.declare "faked_ppx_import" Extension.Context.structure_item
    Ast_pattern.(pstr (pstr_type recursive __ ^:: nil))
    expand
  |> Context_free.Rule.extension

let intf_rule =
  let expand ~loc ~path:_ type_decl =
    let _ = print_endline "in extension point" in
    {psig_desc = Psig_type (Recursive, type_decl); psig_loc = loc }
  in
  Extension.declare "faked_ppx_import" Extension.Context.signature_item
    Ast_pattern.(psig (psig_type recursive __ ^:: nil))
    expand
  |> Context_free.Rule.extension

let () =
  Driver.register_transformation
    ~rules:[ impl_rule; intf_rule ]
    "test"

let () = Ppxlib.Driver.standalone ()
