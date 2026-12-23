from harness import run_suite
from mist.profile import Profile
from mist.style import SGR
from std import testing
from std.testing import TestSuite

import mist


def test_bold() raises:
    testing.assert_equal(
        mist.Style(Profile.ansi).bold().render("Hello─World"), "\x1B[" + SGR.BOLD + "mHello─World\x1B[0m"
    )


def test_faint() raises:
    testing.assert_equal(
        mist.Style(Profile.ansi).faint().render("Hello─World"), "\x1B[" + SGR.FAINT + "mHello─World\x1B[0m"
    )


def test_italic() raises:
    testing.assert_equal(
        mist.Style(Profile.ansi).italic().render("Hello─World"), "\x1B[" + SGR.ITALIC + "mHello─World\x1B[0m"
    )


def test_underline() raises:
    testing.assert_equal(mist.Style(Profile.ansi).underline().render("Hello─World"), "\x1B[4mHello─World\x1B[0m")


def test_blink() raises:
    testing.assert_equal(mist.Style(Profile.ansi).blink().render("Hello─World"), "\x1B[5mHello─World\x1B[0m")


def test_reverse() raises:
    testing.assert_equal(mist.Style(Profile.ansi).reverse().render("Hello─World"), "\x1B[7mHello─World\x1B[0m")


def test_crossout() raises:
    testing.assert_equal(mist.Style(Profile.ansi).strikethrough().render("Hello─World"), "\x1B[9mHello─World\x1B[0m")


def test_bold_faint() raises:
    testing.assert_equal(mist.Style(Profile.ansi).bold().faint().render("Hello─World"), "\x1B[1;2mHello─World\x1B[0m")


def main() raises:
    run_suite(TestSuite.discover_tests[__functions_in_module()]())
