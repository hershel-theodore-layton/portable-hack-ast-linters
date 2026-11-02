/** portable-hack-ast-linters is MIT licensed, see /LICENSE. */
namespace HTL\PhaLinters\Tests;

use namespace HH;
use namespace HH\Lib\{C, Dict, File, OS, Regex, Str, Vec};
use namespace HTL\{Pha, PhaLinters, TestChain};
use function HH\fun_get_function;

<<TestChain\Discover>>
async function linter_fixtures_async(
  TestChain\Chain $chain,
)[defaults]: Awaitable<TestChain\Chain> {
  $linters = vec[
    PhaLinters\assignment_to_empty_list_tuple_or_shape_linter<>,
    PhaLinters\async_function_and_method_linter<>,
    PhaLinters\autoload_your_code_linter<>,
    PhaLinters\camel_cased_methods_underscored_functions_linter<>,
    PhaLinters\concat_merge_or_union_expression_can_be_simplified_linter<>,
    PhaLinters\context_list_must_be_explicit_linter<>,
    PhaLinters\context_list_must_be_explicit_on_io_functions_linter<>,
    PhaLinters\count_expression_can_be_simplified_linter<>,
    PhaLinters\dict_literal_keys_must_be_unique_linter<>,
    PhaLinters\dont_await_in_a_loop_linter<>,
    PhaLinters\dont_create_forwarding_lambdas_linter<>,
    PhaLinters\dont_discard_new_expressions_linter<>,
    PhaLinters\dont_use_asio_join_linter<>,
    PhaLinters\dont_use_hack_collections_linter<>,
    PhaLinters\final_or_abstract_classes_linter<>,
    PhaLinters\generated_file_may_not_be_modified_manually_linter<>,
    PhaLinters\getter_method_could_have_a_context_list_linter<>,
    PhaLinters\group_use_statement_alphabetization_linter<>,
    PhaLinters\group_use_statement_could_be_removed_linter<>,
    PhaLinters\group_use_statement_could_be_simplified_linter<>,
    PhaLinters\group_use_statements_linter<>,
    PhaLinters\keywords_should_be_lowercase_linter<>,
    PhaLinters\lambda_parameter_list_parentheses_can_be_removed_linter<>,
    PhaLinters\method_constant_resolves_to_enclosing_lambda_linter<>,
    PhaLinters\must_use_braces_for_control_flow_linter<>,
    PhaLinters\namespace_private_symbol_linter<>,
    PhaLinters\namespace_private_use_clause_linter<>,
    PhaLinters\negated_is_expression_does_not_need_parens_linter<>,
    PhaLinters\no_elseif_linter<>,
    PhaLinters\no_empty_statements_linter<>,
    PhaLinters\no_final_method_in_final_classes_linter<>,
    PhaLinters\no_string_interpolation_linter<>,
    PhaLinters\no_php_equality_linter<>,
    PhaLinters\no_newline_at_start_of_control_flow_block_linter<>,
    PhaLinters\pragma_could_not_be_parsed_linter<>,
    PhaLinters\prefer_lambdas_linter<>,
    PhaLinters\prefer_semicolon_bodied_namespace_linter<>,
    PhaLinters\prefer_single_quoted_string_literals_linter<>,
    PhaLinters\prefer_use_clause_over_fully_qualified_names_linter<>,
    PhaLinters\prefer_require_once_linter<>,
    PhaLinters\region_comments_must_be_balanced_linter<>,
    PhaLinters\shout_case_enum_members_linter<>,
    PhaLinters\solitary_escape_sequences_should_be_disambiguated_linter<>,
    PhaLinters\unreachable_code_linter<>,
    PhaLinters\unused_pipe_variable_linter<>,
    PhaLinters\unused_use_clause_linter<>,
    PhaLinters\unused_variable_linter<>,
    PhaLinters\use_statement_alphabetization_linter<>,
    PhaLinters\use_statement_could_be_removed_linter<>,
    PhaLinters\use_statement_order_linter<>,
    PhaLinters\use_statement_with_as_linter<>,
    PhaLinters\use_statement_with_leading_backslash_linter<>,
    PhaLinters\use_statement_without_kind_linter<>,
    PhaLinters\variable_name_must_be_lowercase_linter<>,
    PhaLinters\whitespace_linter<>,
  ]
    |> Dict\from_values($$, fun_get_function<>)
    |> Dict\map_keys(
      $$,
      $f ==> Str\slice($f, Str\search_last($f, '\\') as nonnull + 1),
    );

  $linters['disallowed_function_type_or_constant_linter'] =
    PhaLinters\disallowed_function_type_or_constant_linter(shape(
      'functions' => dict[
        'Legacy\\run' => 'Use Modern\\run() instead.',
        'var_dump' => 'Use structured logging instead.',
        '\\Legacy\\Shared' => 'Function advice.',
      ],
      'types' => dict[
        '\\Legacy\\OldType' => 'Use Modern\\NewType instead.',
        'Legacy\\Shared' => 'Type advice.',
        'Vector' => 'Use vec instead.',
        'Legacy\\old_element' => 'Use the new element instead.',
        'Legacy\\OldTrait' => 'Use the new trait instead.',
        'Legacy\\OldException' => 'Use the new exception instead.',
        'Legacy\\OldAttribute' => 'Use the new attribute instead.',
      ],
      'constants' => dict[
        'Legacy\\OLD_VALUE' => 'Use Modern\\NEW_VALUE instead.',
        'Legacy\\OLD_FLAG' => 'Use the new flag instead.',
        '\\Legacy\\Shared' => 'Constant advice.',
      ],
    ));

  $linters['license_header_linter'] = ($script, $_, $_, $_, $pragma_map)[] ==>
    PhaLinters\license_header_linter(
      $script,
      $pragma_map,
      '/* Example License Text */',
    );
  $linters['pragma_prefix_unknown_linter'] = ($script, $_, $_, $_, $map)[] ==>
    PhaLinters\pragma_prefix_unknown_linter(
      $script,
      $map,
      keyset['known_prefix'],
    );
  $linters['shape_type_additional_field_intent_should_be_explicit_linter'] = (
    $script,
    $syntax_index,
    $_,
    $_,
    $pragma_map,
  )[] ==>
    PhaLinters\shape_type_additional_field_intent_should_be_explicit_linter(
      $script,
      $syntax_index,
      $pragma_map,
      '/*_*/',
    );

  $test_groups = await Vec\map_async(
    Vec\concat(
      \glob(__DIR__.'/examples/*.hack') as vec<_>,
      \glob(__DIR__.'/examples/*.hack.invalid') as vec<_>,
    ),
    async $p ==> {
      $name =
        Regex\first_match($p as string, re'#/(\w+)\.hack#') |> $$[1] ?? 'ERROR';
      $linter = idx($linters, $name);

      if ($linter is null) {
        throw new \Exception('ERROR Unknown linter: '.$name);
      }

      $file = File\open_read_only($p);
      using (
        $file->closeWhenDisposed(),
        $file->tryLockx(File\LockType::SHARED)
      ) {
        $contents = await $file->readAllAsync();
      }

      try {
        $autofix_file = File\open_read_only($p.'.autofix');
        using (
          $autofix_file->closeWhenDisposed(),
          $autofix_file->tryLockx(File\LockType::SHARED)
        ) {
          $autofix_contents = await $autofix_file->readAllAsync();
        }
      } catch (OS\NotFoundException $e) {
        $autofix_contents = null;
      }

      return tuple(
        $linter,
        $name,
        Str\strip_prefix($p, __DIR__.'/examples/'),
        $contents,
        $autofix_contents,
      );
    },
  );

  $chain = $chain->group(__FUNCTION__);
  foreach (
    $test_groups as
      list($linter, $linter_name, $fixture_name, $full_file, $autofix)
  ) {
    // Fixture markers are comments; region markers are not separators.
    foreach (
      Regex\split($full_file, re'~(?=//\#\#! )~') |> Vec\filter($$) as
        $case_number => $test
    ) {
      $chain = $chain->test(
        $fixture_name.':'.(string)$case_number,
        ()[] ==> assert_linter_fixture($linter, $linter_name, $test, $autofix),
      );
    }
  }
  $chain = $chain->testWith2Params(
    'Unused variable rename collisions',
    () ==> vec[
      tuple('function f(): int { $_x = 1; $x = 2; return $_x; }', false),
      tuple('function f(int $x, int $_x): int { return $_x; }', false),
      tuple('function f(int $x): void {} function g(int $_x): void {}', false),
      tuple('function f(): void { $x = 1; $_ = () ==> $_x; }', false),
      tuple('function f(): void { $x = 1; /* $_x */ }', false),
      tuple('function f(): void { $x = 1; echo \'$_x\'; }', false),
      tuple('function f(int $x, int $_xyz): int { return $_xyz; }', false),
      tuple('function f(): void { $x = 1; }', true),
      tuple('function f(int $x): void {}', true),
    ],
    ($code, $has_patch) ==> {
      list($script, $_) = Pha\parse($code, Pha\create_context());
      $si = Pha\create_syntax_kind_index($script);
      $ti = Pha\create_token_kind_index($script);
      $errors = PhaLinters\unused_variable_linter(
        $script,
        $si,
        $ti,
        Pha\create_name_resolver_v2($script, $si, $ti),
        Pha\create_pragma_map($script, $si),
      );
      invariant(
        C\count($errors) === 1,
        'The unused variable must still be reported.',
      );
      $patch = $errors[0]->getPatches();
      invariant(
        ($patch is nonnull) === $has_patch,
        'Unexpected autofix availability.',
      );
      if ($patch is nonnull) {
        invariant(
          Pha\patches_apply($patch) === Str\replace($code, '$x', '$_x'),
          'The safe rename must preserve the rest of the source.',
        );
      }
    },
  );
  $chain = $chain->test('Disallowed symbol configuration and advice', ()[] ==> {
    list($script, $_) = Pha\parse(
      'namespace Legacy; use type HTL\\Pragma\\Pragmas; '.
      "<<file: Pragmas(vec['PhaLinters', ".
      "'fixme:disallowed_function_type_or_constant'])>> ".
      'function example(): void { '.
      'Shared(); new Shared(); $value = Shared; }',
      Pha\create_context(),
    );
    $syntax_index = Pha\create_syntax_kind_index($script);
    $token_index = Pha\create_token_kind_index($script);
    $resolver =
      Pha\create_name_resolver_v2($script, $syntax_index, $token_index);
    $pragma_map = Pha\create_pragma_map($script, $syntax_index);
    $configurations = vec[
      tuple(PhaLinters\merge_disallowed_entities(), vec[]),
      tuple(shape('functions' => dict['Legacy\\Shared' => '']), vec['']),
      tuple(
        shape('types' => dict['\\Legacy\\Shared' => 'Type advice.']),
        vec['Type advice.'],
      ),
      tuple(
        shape('constants' => dict['Legacy\\Shared' => 'Constant advice.']),
        vec['Constant advice.'],
      ),
      tuple(
        PhaLinters\merge_disallowed_entities(
          shape(
            'functions' => dict['Legacy\\Shared' => 'Function advice.'],
            'types' => dict['\\Legacy\\Shared' => 'Type advice.'],
          ),
          shape(),
          shape('functions' => dict[]),
          shape(
            'functions' => dict['\\Legacy\\Shared' => 'Later advice.'],
            'constants' => dict['Legacy\\Shared' => 'Constant advice.'],
          ),
        ),
        vec['Function advice.', 'Type advice.', 'Constant advice.'],
      ),
      tuple(
        shape(
          'functions' => dict['\\Legacy\\Shared' => 'Function advice.'],
          'types' => dict['Legacy\\Shared' => 'Type advice.'],
          'constants' => dict['\\Legacy\\Shared' => 'Constant advice.'],
        ),
        vec['Function advice.', 'Type advice.', 'Constant advice.'],
      ),
    ];
    foreach ($configurations as list($configuration, $expected)) {
      $linter =
        PhaLinters\disallowed_function_type_or_constant_linter($configuration);
      $errors =
        $linter($script, $syntax_index, $token_index, $resolver, $pragma_map);
      invariant(
        Vec\map($errors, $e ==> $e->getDescription()) === $expected,
        'Expected advice for the configured symbol kinds in source order',
      );
      foreach ($errors as $error) {
        invariant($error->isIgnored(), 'Expected file pragma suppression');
        invariant($error->getPatches() is null, 'Expected no autofix');
      }
    }
  });
  $chain = $chain->test('Prefer HSL preset', ()[] ==> {
    list($script, $_) = Pha\parse(
      'namespace Client; use function strlen as byte_length; '.
      'use function mb_strlen as text_length; '.
      'use function curl_exec as request; use const M_PI as pi; '.
      'function count(): int { return 0; } '.
      'function example(): void { '.
      '\\count(vec[]); byte_length("text"); '.
      '$read = \\file_get_contents<>; '.
      '\\array_map($x ==> $x, vec[]); \\sort(inout $values); '.
      '\\strpos("text", "x"); \\random_int(0, 1); '.
      '\\preg_match("/x/", "text"); '.
      'text_length("text"); \\mb_substr("text", 0, 2); '.
      '$limits = tuple(\\PHP_INT_MAX, \\PHP_INT_MIN, \\NAN, pi, \\M_E); '.
      'request($curl); \\sleep(1); $connect = \\mysql_connect<>; '.
      '\\mysql_query("SELECT 1"); '.
      '$hsl = tuple(\\HH\\Lib\\Math\\INT64_MAX, \\HH\\Lib\\Math\\NAN); '.
      '\\HH\\Asio\\usleep(1); \\HH\\Asio\\curl_exec($curl); '.
      '\\AsyncMysqlClient::connect("host", 3306, "db", "user", "pass"); '.
      '\\HH\\Lib\\C\\count(vec[]); \\Client\\count(); count(); }',
      Pha\create_context(),
    );
    $syntax_index = Pha\create_syntax_kind_index($script);
    $token_index = Pha\create_token_kind_index($script);
    $resolver =
      Pha\create_name_resolver_v2($script, $syntax_index, $token_index);
    $pragma_map = Pha\create_pragma_map($script, $syntax_index);
    $preset = PhaLinters\disallowed_entities_preset_prefer_hsl();
    $preset_linter =
      PhaLinters\disallowed_function_type_or_constant_linter($preset);
    $preset_errors = $preset_linter(
      $script,
      $syntax_index,
      $token_index,
      $resolver,
      $pragma_map,
    );
    invariant(
      Str\contains($preset_errors[0]->getDescription(), 'C\\count'),
      'Expected the HSL count recommendation before project overrides',
    );
    $linter = PhaLinters\disallowed_function_type_or_constant_linter(
      PhaLinters\merge_disallowed_entities(
        shape('functions' => dict['\\count' => 'Project count advice.']),
        $preset,
      ),
    );
    $errors =
      $linter($script, $syntax_index, $token_index, $resolver, $pragma_map);
    invariant(C\count($errors) === 19, 'Expected only PHP builtin references');
    foreach (
      Vec\zip(
        $errors,
        vec[
          'Project count advice.',
          'Str\\length',
          'File\\open_read_only',
          'Vec\\map',
          'Vec\\sort',
          'Str\\search',
          'SecureRandom\\int',
          'Regex\\first_match',
          'Str\\length_l',
          'Str\\slice_l',
          'Math\\INT64_MAX',
          'Math\\INT64_MIN',
          'Math\\NAN',
          'Math\\PI; precision differs',
          'Math\\E; precision differs',
          'HH\\Asio\\curl_exec',
          'HH\\Asio\\usleep',
          'AsyncMysqlClient::connect',
          'AsyncMysqlConnection::queryAsync',
        ],
      ) as list($error, $advice)
    ) {
      invariant(
        Str\contains($error->getDescription(), $advice),
        'Expected HSL migration advice in source order',
      );
      invariant(
        $error->getPatches() is null,
        'Expected advice without autofix',
      );
    }
  });
  $chain = $chain->test('Disallowed nameof references', ()[] ==> {
    $source = '//##! 3 Nameof references'.
      "\n".
      'namespace Legacy; use type Legacy\\OldType as Old; '.
      'function example(): void { '.
      '$a = nameof \\Legacy\\OldType; $b = nameof OldType; '.
      '$c = nameof Old; }';
    list($script, $_) = Pha\parse($source, Pha\create_context());
    $syntax_index = Pha\create_syntax_kind_index($script);
    // Older HHVM parsers do not support nameof.
    if (
      C\is_empty(
        Pha\index_get_nodes_by_kind($syntax_index, Pha\KIND_NAMEOF_EXPRESSION),
      )
    ) {
      return;
    }
    assert_linter_fixture(
      $linters['disallowed_function_type_or_constant_linter'],
      'disallowed_function_type_or_constant_linter',
      $source,
      $source,
    );
  });
  $chain = $chain->test('License headers precede code', ()[] ==> {
    $header = '/* Example License Text */';
    foreach (
      vec[
        tuple($header."\nfunction f(): void {}", false),
        tuple("// File comment\n".$header."\nclass C {}", false),
        tuple($header, false),
        tuple('', true),
        tuple('// Unrelated comment', true),
        tuple('function f(): void { '.$header.' }', true),
        tuple('class C { '.$header.' }', true),
        tuple('namespace N { '.$header.' }', true),
        tuple('function f(): void {} '.$header, true),
        tuple('function f(): void {} '.$header.' class C {}', true),
        tuple('<<A("'.$header.'")>> function f(): void {}', true),
        tuple("<?hh\n".$header."\nfunction f(): void {}", false),
        tuple("<?hh\nfunction f(): void { ".$header.' }', true),
      ] as list($source, $missing)
    ) {
      list($script, $_) = Pha\parse($source, Pha\create_context());
      $syntax_index = Pha\create_syntax_kind_index($script);
      $pragma_map = Pha\create_pragma_map($script, $syntax_index);
      $errors = PhaLinters\license_header_linter($script, $pragma_map, $header);
      invariant(
        C\count($errors) === ($missing ? 1 : 0),
        'Unexpected license header result for %s',
        $source,
      );
      if (!$missing) {
        continue;
      }
      $fixed = C\onlyx($errors)->getPatches() as nonnull
        |> Pha\patches_apply($$);
      $expected = Str\starts_with($source, "<?hh\n")
        ? "<?hh\n".$header."\n".Str\strip_prefix($source, "<?hh\n")
        : $header."\n".$source;
      invariant($fixed === $expected, 'Expected header insertion before code');
      list($fixed_script, $_) = Pha\parse($fixed, Pha\create_context());
      $fixed_index = Pha\create_syntax_kind_index($fixed_script);
      invariant(
        C\is_empty(PhaLinters\license_header_linter(
          $fixed_script,
          Pha\create_pragma_map($fixed_script, $fixed_index),
          $header,
        )),
        'Expected the inserted header to satisfy the rule',
      );
    }
  });
  return $chain;
}

function assert_linter_fixture(
  (function(
    Pha\Script,
    Pha\SyntaxIndex,
    Pha\TokenIndex,
    Pha\Resolver,
    Pha\PragmaMap,
  )[]: vec<PhaLinters\LintError>) $linter,
  string $linter_name,
  string $test,
  ?string $autofix,
)[]: void {
  $ctx = Pha\create_context();
  list($script, $ctx) = Pha\parse($test, $ctx);
  $syntax_index = Pha\create_syntax_kind_index($script);
  $token_index = Pha\create_token_kind_index($script);
  $resolver = Pha\create_name_resolver_v2($script, $syntax_index, $token_index);
  $pragma_map = Pha\create_pragma_map($script, $syntax_index);

  $expected_errors = Regex\every_match($test, re'/\#! (?<err_cnt>\d+)\s/');
  invariant(
    C\count($expected_errors) === 1,
    "Failed to parse error count directive:\n%s",
    $test,
  );
  $expected = C\onlyx($expected_errors);
  $err_cnt = Str\to_int($expected['err_cnt']) as nonnull;
  $should_be_a_noop =
    $linter_name === 'no_elseif_linter' && \HHVM_VERSION_ID >= 415800;
  if ($should_be_a_noop) {
    $err_cnt = 0;
  }

  $lint_errors =
    $linter($script, $syntax_index, $token_index, $resolver, $pragma_map);
  invariant(
    C\count($lint_errors) === $err_cnt,
    "Expected %d errors, got %d: %s\n%s",
    $err_cnt,
    C\count($lint_errors),
    Str\join(Vec\map($lint_errors, $e ==> $e->toString()), "\n"),
    $test,
  );

  invariant(
    $autofix is nonnull,
    'Expected an autofix file for %s',
    $linter_name,
  );
  $patches = Vec\map($lint_errors, $e ==> $e->getPatches())
    |> Vec\filter_nulls($$);
  $autofixed = !C\is_empty($patches)
    ? Pha\patches_combine_without_conflict_resolution($patches)
      |> Pha\patches_apply($$)
    : Pha\node_get_code($script, Pha\SCRIPT_NODE);
  invariant(
    Str\contains($autofix, $autofixed) || $should_be_a_noop,
    "The autofix for %s was not found in the autofix file.\n%s",
    $linter_name,
    $autofixed,
  );
}
