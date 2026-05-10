option(max_width, 100, between(0, 100)).
option(hard_tabs, false, element([false,true])).
option(tab_spaces, 4, between(0, 8)).
option(newline_style, "Auto", element(["Auto"])).
option(indent_style, "Block", element(["Block"])).
option(use_small_heuristics, "Default", element(["Default"])).
option(fn_call_width, 60, between(0, 60)).
option(attr_fn_like_width, 70, between(0, 70)).
option(struct_lit_width, 18, between(0, 18)).
option(struct_variant_width, 35, between(0, 35)).
option(array_width, 60, between(0, 60)).
option(chain_width, 60, between(0, 60)).
option(single_line_if_else_max_width, 50, between(0, 50)).
option(wrap_comments, false, element([false,true])).
option(format_code_in_doc_comments, false, element([false,true])).
option(doc_comment_code_block_width, 100, between(0, 100)).
option(comment_width, 80, between(0, 80)).
option(normalize_comments, false, element([false,true])).
option(normalize_doc_attributes, false, element([false,true])).
option(format_strings, false, element([false,true])).
option(format_macro_matchers, false, element([false,true])).
option(format_macro_bodies, true, element([true,false])).
option(hex_literal_case, "Preserve", element(["Preserve"])).
option(empty_item_single_line, true, element([true,false])).
option(struct_lit_single_line, true, element([true,false])).
option(fn_single_line, false, element([false,true])).
option(where_single_line, false, element([false,true])).
option(imports_indent, "Block", element(["Block"])).
option(imports_layout, "Mixed", element(["Mixed"])).
option(imports_granularity, "Preserve", element(["Preserve"])).
option(group_imports, "Preserve", element(["Preserve"])).
option(reorder_imports, true, element([true,false])).
option(reorder_modules, true, element([true,false])).
option(reorder_impl_items, false, element([false,true])).
option(type_punctuation_density, "Wide", element(["Wide"])).
option(space_before_colon, false, element([false,true])).
option(space_after_colon, true, element([true,false])).
option(spaces_around_ranges, false, element([false,true])).
option(binop_separator, "Front", element(["Front"])).
option(remove_nested_parens, true, element([true,false])).
option(combine_control_expr, true, element([true,false])).
option(short_array_element_width_threshold, 10, between(0, 10)).
option(overflow_delimited_expr, false, element([false,true])).
option(struct_field_align_threshold, 0, between(0, 4)).
option(enum_discrim_align_threshold, 0, between(0, 4)).
option(match_arm_blocks, true, element([true,false])).
option(match_arm_leading_pipes, "Never", element(["Never"])).
option(force_multiline_blocks, false, element([false,true])).
option(fn_args_layout, "Tall", element(["Tall"])).
option(brace_style, "SameLineWhere", element(["SameLineWhere"])).
option(control_brace_style, "AlwaysSameLine", element(["AlwaysSameLine"])).
option(trailing_semicolon, true, element([true,false])).
option(trailing_comma, "Vertical", element(["Vertical"])).
option(match_block_trailing_comma, false, element([false,true])).
option(blank_lines_upper_bound, 1, between(0, 4)).
option(blank_lines_lower_bound, 0, between(0, 4)).
option(edition, "2015", element(["2015"])).
option(version, "One", element(["One"])).
option(inline_attribute_width, 0, between(0, 4)).
option(format_generated_files, true, element([true,false])).
option(merge_derives, true, element([true,false])).
option(use_try_shorthand, false, element([false,true])).
option(use_field_init_shorthand, false, element([false,true])).
option(force_explicit_abi, true, element([true,false])).
option(condense_wildcard_suffixes, false, element([false,true])).
option(color, "Auto", element(["Auto"])).
option(required_version, "1.5.1", element([])).
option(unstable_features, false, element([false,true])).
option(disable_all_formatting, false, element([false,true])).
option(skip_children, false, element([false,true])).
option(hide_parse_errors, false, element([false,true])).
option(error_on_line_overflow, false, element([false,true])).
option(error_on_unformatted, false, element([false,true])).
option(ignore, [], element([[]])).
option(emit_mode, "Files", element(["Files"])).
option(make_backup, false, element([false,true])).
