from __future__ import annotations

import importlib.util
import sys
import tempfile
import unittest
from pathlib import Path


MODULE_PATH = Path(__file__).with_name("convert_turboasm.py")
SPEC = importlib.util.spec_from_file_location("convert_turboasm", MODULE_PATH)
assert SPEC is not None and SPEC.loader is not None
convert_turboasm = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = convert_turboasm
SPEC.loader.exec_module(convert_turboasm)


class TurboConverterWhitespaceTests(unittest.TestCase):
    def make_converter(self) -> object:
        root = Path(__file__).resolve().parents[1]
        return convert_turboasm.TurboConverter(
            source=root / "Credits.ssd" / "CREDITS2.original.S",
            output=root / "Credits.ssd" / "CREDITS2.converted.S",
            root=root,
            defines={},
        )

    def test_preserves_spacing_for_plain_instruction_lines(self) -> None:
        converted = self.make_converter().convert("go_super:       clr.l   -(sp)\n")
        self.assertEqual(converted, "go_super:       clr.l   -(sp)\n")

    def test_preserves_label_spacing_when_part_becomes_comment(self) -> None:
        converted = self.make_converter().convert("base:         >PART\n")
        self.assertEqual(converted, "base: ; >PART\n")

    def test_normalizes_equ_spacing(self) -> None:
        converted = self.make_converter().convert("screen_size   EQU 200*160\n")
        self.assertEqual(converted, "screen_size equ 200*160\n")

    def test_base_dc_w_rewrite_keeps_converted_spacing(self) -> None:
        converted = self.make_converter().convert(
            "              BASE DC.W,sequence_routs\n"
            "              DC.W seq_jurie,50*6 ; red dots\n"
        )
        self.assertEqual(
            converted,
            "              ; BASE DC.W,sequence_routs\n"
            "              dc.w seq_jurie-sequence_routs, 50*6; red dots\n",
        )

    def test_opt_o_plus_maps_to_rmac_oall(self) -> None:
        converted = self.make_converter().convert("                OPT O+\n")
        self.assertEqual(converted, '                .opt "+oall"\n')

    def test_opt_o_minus_maps_to_rmac_oall_disable(self) -> None:
        converted = self.make_converter().convert("                OPT O-\n")
        self.assertEqual(converted, '                .opt "~oall"\n')

    def test_jmp_zero_trampoline_forces_long_absolute(self) -> None:
        converted = self.make_converter().convert("clear_end_j:      jmp   0               ;jump to routine\n")
        self.assertEqual(converted, "clear_end_j:      jmp   0.l               ;jump to routine\n")

    def test_base_dc_w_rewrite_does_not_confuse_prefix_matches(self) -> None:
        converted = self.make_converter().convert(
            "              BASE DC.W,cube\n"
            "cube:         DC.W init_cube\n"
            "              DC.W cube_x_p\n"
        )
        self.assertEqual(
            converted,
            "              ; BASE DC.W,cube\n"
            "cube: dc.w init_cube-cube\n"
            "              dc.w cube_x_p-cube\n",
        )

    def test_ibytes_normalizes_spacing_after_label(self) -> None:
        converted = self.make_converter().convert("intro_pic:    IBYTES 'CHINTMP2.CA1'\n")
        self.assertEqual(converted, 'intro_pic: incbin "CHINTMP2.CA1"\n')

    def test_ds_b_commented_ibytes_becomes_incbin_when_file_exists(self) -> None:
        with tempfile.TemporaryDirectory() as tmpdir:
            tmp = Path(tmpdir)
            source = tmp / "demo.original.S"
            asset = tmp / "data.bin"
            asset.write_bytes(b"abcd")
            source.write_text("", encoding="latin1")
            converter = convert_turboasm.TurboConverter(
                source=source,
                output=tmp / "demo.converted.S",
                root=tmp,
                defines={},
            )
            converted = converter.convert("fade_tab: DS.B 4 ;IBYTES 'data.bin'\n")
            self.assertEqual(converted, 'fade_tab: incbin "data.bin"\n')

    def test_ds_b_commented_ibytes_accepts_larger_file(self) -> None:
        with tempfile.TemporaryDirectory() as tmpdir:
            tmp = Path(tmpdir)
            source = tmp / "demo.original.S"
            asset = tmp / "data.bin"
            asset.write_bytes(b"abcdef")
            source.write_text("", encoding="latin1")
            converter = convert_turboasm.TurboConverter(
                source=source,
                output=tmp / "demo.converted.S",
                root=tmp,
                defines={},
            )
            converted = converter.convert("fade_tab: DS.B 4 ;IBYTES 'data.bin'\n")
            self.assertEqual(converted, 'fade_tab: incbin "data.bin"\n')

    def test_dc_b_keeps_string_only_lines_unchanged(self) -> None:
        converted = self.make_converter().convert('              DC.B "Hello world"\n')
        self.assertEqual(converted, '              DC.B "Hello world"\n')

    def test_dc_b_rewrites_doubled_quote_strings_for_rmac(self) -> None:
        converted = self.make_converter().convert("              DC.B 'Winona''s yummy'\n")
        self.assertEqual(converted, '              dc.b "Winona\'s yummy"\n')

    def test_conditional_label_becomes_bare_label_line(self) -> None:
        converted = self.make_converter().convert("music_play:     IFEQ music\n")
        self.assertEqual(converted, "music_play:\nif (music)=0\n")

    def test_comment_only_label_normalizes_gap_before_comment(self) -> None:
        converted = self.make_converter().convert("try_t:                                  ;       DC.B 0,0\n")
        self.assertEqual(converted, "try_t: ;       DC.B 0,0\n")

    def test_dc_b_mixed_elements_use_converted_spacing(self) -> None:
        converted = self.make_converter().convert('go_t:           DC.B 7," SORT OUT THOSE",0\n')
        self.assertEqual(converted, "go_t: dc.b 7, ' SORT OUT THOSE', 0\n")

    def test_star_comment_lines_pass_through_unchanged(self) -> None:
        converted = self.make_converter().convert("*  Integer Square Root (32 to 16 bit).                                  *\n")
        self.assertEqual(converted, "*  Integer Square Root (32 to 16 bit).                                  *\n")

    def test_comment_lines_with_control_bytes_are_sanitized(self) -> None:
        converted = self.make_converter().convert(";'\n'=sync, '\x1b'=exit\r\n")
        self.assertEqual(converted, "; '<LF>'=sync, '<ESC>'=exit\n")

    def test_quote_started_metadata_lines_become_sanitized_comments(self) -> None:
        converted = self.make_converter().convert("'=sync, '\t'+val(.b)=delay, '\x1b'=exit\n")
        self.assertEqual(converted, "; '=sync, '<TAB>'+val(.b)=delay, '<ESC>'=exit<LF>\n")

    def test_text_can_move_a_preceding_constant_line(self) -> None:
        converted = self.make_converter().convert("max_r           EQU 200\n\n                TEXT\n")
        self.assertEqual(converted, "                text\nmax_r equ 200\n\n")


if __name__ == "__main__":
    unittest.main()
