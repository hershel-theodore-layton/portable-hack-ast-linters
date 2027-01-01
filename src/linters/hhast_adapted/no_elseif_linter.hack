/** portable-hack-ast-linters is MIT licensed, see /LICENSE. */
namespace HTL\PhaLinters;

use namespace HTL\Pha;

/** Kept for existing configurations. Supported parsers no longer emit elseif. */
function no_elseif_linter(
  Pha\Script $_,
  Pha\SyntaxIndex $_,
  Pha\TokenIndex $_,
  Pha\Resolver $_,
  Pha\PragmaMap $_,
)[]: vec<LintError> {
  return vec[];
}
