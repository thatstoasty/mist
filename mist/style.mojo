"""The `Style` type for composing ANSI text styles and colors."""
from mist.profile import Profile

from mist.color import Color


# Text formatting sequences
struct SGR:
    """Enum of ANSI SGR (Select Graphic Rendition) sequences."""

    comptime RESET = "0"
    """Reset all style."""
    comptime BOLD = "1"
    """Make text bold."""
    comptime FAINT = "2"
    """Make text faint."""
    comptime ITALIC = "3"
    """Make text italic."""
    comptime UNDERLINE = "4"
    """Make text underlined."""
    comptime SLOW_BLINK = "5"
    """Make text blink slowly."""
    comptime RAPID_BLINK = "6"
    """Make text blink rapidly."""
    comptime REVERSE = "7"
    """Reverse foreground and background colors."""
    comptime CONCEAL = "8"
    """Conceal text (not widely supported)."""
    comptime STRIKETHROUGH = "9"
    """Strikethrough text."""
    comptime NO_BOLD = "21"
    """Disable bold text."""
    comptime NORMAL_INTENSITY = "22"
    """Disable faint text."""
    comptime NO_ITALIC = "23"
    """Disable italic text."""
    comptime NO_UNDERLINE = "24"
    """Disable underlined text."""
    comptime NO_BLINK = "25"
    """Disable blinking text."""
    comptime NO_REVERSE = "27"
    """Disable reverse."""
    comptime NO_CONCEAL = "28"
    """Disable concealed text."""
    comptime NO_STRIKETHROUGH = "29"
    """Disable strikethrough text."""
    comptime BLACK_FOREGROUND_COLOR = "30"
    """Set foreground color to black."""
    comptime RED_FOREGROUND_COLOR = "31"
    """Set foreground color to red."""
    comptime GREEN_FOREGROUND_COLOR = "32"
    """Set foreground color to green."""
    comptime YELLOW_FOREGROUND_COLOR = "33"
    """Set foreground color to yellow."""
    comptime BLUE_FOREGROUND_COLOR = "34"
    """Set foreground color to blue."""
    comptime MAGENTA_FOREGROUND_COLOR = "35"
    """Set foreground color to magenta."""
    comptime CYAN_FOREGROUND_COLOR = "36"
    """Set foreground color to cyan."""
    comptime WHITE_FOREGROUND_COLOR = "37"
    """Set foreground color to white."""
    comptime EXTENDED_FOREGROUND_COLOR = "38"
    """Set extended foreground color."""
    comptime DEFAULT_FOREGROUND_COLOR = "39"
    """Set default foreground color."""
    comptime BLACK_BACKGROUND_COLOR = "40"
    """Set background color to black."""
    comptime RED_BACKGROUND_COLOR = "41"
    """Set background color to red."""
    comptime GREEN_BACKGROUND_COLOR = "42"
    """Set background color to green."""
    comptime YELLOW_BACKGROUND_COLOR = "43"
    """Set background color to yellow."""
    comptime BLUE_BACKGROUND_COLOR = "44"
    """Set background color to blue."""
    comptime MAGENTA_BACKGROUND_COLOR = "45"
    """Set background color to magenta."""
    comptime CYAN_BACKGROUND_COLOR = "46"
    """Set background color to cyan."""
    comptime WHITE_BACKGROUND_COLOR = "47"
    """Set background color to white."""
    comptime EXTENDED_BACKGROUND_COLOR = "48"
    """Set extended background color."""
    comptime DEFAULT_BACKGROUND_COLOR = "49"
    """Set default background color."""
    comptime OVERLINE = "53"
    """Make text overlined."""
    comptime EXTENDED_UNDERLINE_COLOR = "58"
    """Set extended underline color."""
    comptime DEFAULT_UNDERLINE_COLOR = "59"
    """Set default underline color."""
    comptime BRIGHT_BLACK_FOREGROUND_COLOR = "90"
    """Set foreground color to bright black."""
    comptime BRIGHT_RED_FOREGROUND_COLOR = "91"
    """Set foreground color to bright red."""
    comptime BRIGHT_GREEN_FOREGROUND_COLOR = "92"
    """Set foreground color to bright green."""
    comptime BRIGHT_YELLOW_FOREGROUND_COLOR = "93"
    """Set foreground color to bright yellow."""
    comptime BRIGHT_BLUE_FOREGROUND_COLOR = "94"
    """Set foreground color to bright blue."""
    comptime BRIGHT_MAGENTA_FOREGROUND_COLOR = "95"
    """Set foreground color to bright magenta."""
    comptime BRIGHT_CYAN_FOREGROUND_COLOR = "96"
    """Set foreground color to bright cyan."""
    comptime BRIGHT_WHITE_FOREGROUND_COLOR = "97"
    """Set foreground color to bright white."""
    comptime BRIGHT_BLACK_BACKGROUND_COLOR = "100"
    """Set background color to bright black."""
    comptime BRIGHT_RED_BACKGROUND_COLOR = "101"
    """Set background color to bright red."""
    comptime BRIGHT_GREEN_BACKGROUND_COLOR = "102"
    """Set background color to bright green."""
    comptime BRIGHT_YELLOW_BACKGROUND_COLOR = "103"
    """Set background color to bright yellow."""
    comptime BRIGHT_BLUE_BACKGROUND_COLOR = "104"
    """Set background color to bright blue."""
    comptime BRIGHT_MAGENTA_BACKGROUND_COLOR = "105"
    """Set background color to bright magenta."""
    comptime BRIGHT_CYAN_BACKGROUND_COLOR = "106"
    """Set background color to bright cyan."""
    comptime BRIGHT_WHITE_BACKGROUND_COLOR = "107"
    """Set background color to bright white."""


# ANSI Operations
comptime ESCAPE = "\x1b"
"""Escape character."""
comptime BEL = "\x07"
"""Bell character."""
comptime CSI = "\x1b["
"""Control Sequence Introducer."""
comptime OSC = "\x1b]"
"""Operating System Command."""
comptime ST = "\x1b\\"
"""String Terminator."""

comptime CLEAR = "\x1b[2J\x1b[H"
"""Clear terminal and return cursor to top left."""
comptime RESET_STYLE = CSI + SGR.RESET + "m"
"""Reset all style."""


@fieldwise_init
struct Style(Defaultable, ImplicitlyCopyable, Writable):
    """Style stores a list of styles to format text with.
    These styles are ANSI sequences which modify text (and control the terminal).
    In reality, these styles are turning visual terminal features on and off around the text it's styling.

    This struct should be considered immutable and each style added returns a new instance of itself
    rather than modifying the struct in place.

    Examples:
    ```mojo
    import mist

    var style = mist.Style().foreground(0xE88388)
    print(style.render("Hello World"))
    ```
    """

    var styles: String
    """The ANSI styles to apply to the text, already joined with `;` separators.

    Held joined rather than as a list because every style added copied the whole
    list, and every render re-joined it. The rendered form is the only form
    either operation ever wanted.
    """
    var profile: Profile
    """The color profile to use for color conversion."""

    def __init__(out self, profile: Profile, var styles: List[String] = List[String]()):
        """Constructs a Style.

        Args:
            profile: The color profile to use for color conversion.
            styles: The list of ANSI styles to apply to the text.
        """
        self.styles = ";".join(styles)
        self.profile = profile

    def __init__(out self, profile: Profile, var styles: String):
        """Constructs a Style from styles already joined with `;` separators.

        Args:
            profile: The color profile to use for color conversion.
            styles: The ANSI styles to apply, joined with `;`.
        """
        self.styles = styles^
        self.profile = profile

    def __init__(out self):
        """Constructs a Style. This constructor is not compile time friendly, because
        the default constructor for a Profile checks the terminal color profile.
        """
        self.styles = String()
        self.profile = Profile()

    def __init__(out self, *, copy: Self):
        """Creates a copy of the Style.

        Args:
            copy: The Style to copy.
        """
        self.profile = copy.profile
        self.styles = copy.styles.copy()

    def add_style(self, style: StringSpan[...]) -> Self:
        """Creates a copy of Self with `style` appended to its styles, and returns that.

        Args:
            style: The ANSI style to add to the list of style.

        Returns:
            A new Style with the added style.

        #### Notes:
        - The style being added must be a valid ANSI SGR sequence.
        - You can use the `SGR` enum for some common styles to apply.
        """
        var styles = String(capacity_bytes=self.styles.byte_length() + style.byte_length() + 1)
        styles.write(self.styles)
        if styles:
            styles.write(";")
        styles.write(style)

        return Self(self.profile, styles^)

    @always_inline
    def bold(self) -> Self:
        """Makes the text bold when rendered.

        Returns:
            A new Style with the bold style added.
        """
        return self.add_style(SGR.BOLD)

    @always_inline
    def disable_bold(self) -> Self:
        """Disables the bold style.

        Returns:
            A new Style with the bold style disabled.
        """
        return self.add_style(SGR.NO_BOLD)

    @always_inline
    def faint(self) -> Self:
        """Makes the text faint when rendered.

        Returns:
            A new Style with the faint style added.
        """
        return self.add_style(SGR.FAINT)

    @always_inline
    def disable_faint(self) -> Self:
        """Disables the faint style.

        Returns:
            A new Style with the faint style disabled.
        """
        return self.add_style(SGR.NORMAL_INTENSITY)

    @always_inline
    def italic(self) -> Self:
        """Makes the text italic when rendered.

        Returns:
            A new Style with the italic style added.
        """
        return self.add_style(SGR.ITALIC)

    @always_inline
    def disable_italic(self) -> Self:
        """Disables the italic style.

        Returns:
            A new Style with the italic style disabled.
        """
        return self.add_style(SGR.NO_ITALIC)

    @always_inline
    def underline(self) -> Self:
        """Makes the text underlined when rendered.

        Returns:
            A new Style with the underline style added.
        """
        return self.add_style(SGR.UNDERLINE)

    @always_inline
    def disable_underline(self) -> Self:
        """Disables the underline style.

        Returns:
            A new Style with the underline style disabled.
        """
        return self.add_style(SGR.NO_UNDERLINE)

    @always_inline
    def blink(self) -> Self:
        """Makes the text blink when rendered.

        Returns:
            A new Style with the blink style added.
        """
        return self.add_style(SGR.SLOW_BLINK)

    @always_inline
    def disable_blink(self) -> Self:
        """Disables the blink style.

        Returns:
            A new Style with the blink style disabled.
        """
        return self.add_style(SGR.NO_BLINK)

    @always_inline
    def rapid_blink(self) -> Self:
        """Makes the text rapidly blink when rendered.

        Returns:
            A new Style with the rapid blink style added.
        """
        return self.add_style(SGR.RAPID_BLINK)

    @always_inline
    def reverse(self) -> Self:
        """Makes the text have reversed background and foreground colors when rendered.

        Returns:
            A new Style with the reverse style added.
        """
        return self.add_style(SGR.REVERSE)

    @always_inline
    def disable_reverse(self) -> Self:
        """Disables the reverse style.

        Returns:
            A new Style with the reverse style disabled.
        """
        return self.add_style(SGR.NO_REVERSE)

    @always_inline
    def conceal(self) -> Self:
        """Makes the text concealed when rendered.

        Returns:
            A new Style with the conceal style added.
        """
        return self.add_style(SGR.CONCEAL)

    @always_inline
    def disable_conceal(self) -> Self:
        """Disables the conceal style.

        Returns:
            A new Style with the conceal style disabled.
        """
        return self.add_style(SGR.NO_CONCEAL)

    @always_inline
    def strikethrough(self) -> Self:
        """Makes the text crossed out when rendered.

        Returns:
            A new Style with the strikethrough style added.
        """
        return self.add_style(SGR.STRIKETHROUGH)

    @always_inline
    def disable_strikethrough(self) -> Self:
        """Disables the strikethrough style.

        Returns:
            A new Style with the strikethrough style disabled.
        """
        return self.add_style(SGR.NO_STRIKETHROUGH)

    @always_inline
    def overline(self) -> Self:
        """Makes the text overlined when rendered.

        Returns:
            A new Style with the overline style added.
        """
        return self.add_style(SGR.OVERLINE)

    def background(self, *, color: Color) -> Self:
        """Set the background color of the text when it's rendered.

        Args:
            color: The color value to set the background to. This can be a hex value, an ANSI color, or an RGB color.

        Returns:
            A new Style with the background color set.
        """
        match color:
            case .ascii():
                return self.copy()
            case _:
                return self.add_style(color.sequence[is_background=True]())

    @always_inline
    def background(self, color: UInt32) -> Self:
        """Shorthand for using the style profile to set the background color of the text.

        Args:
            color: The color value to set the background to. This can be a hex value, an ANSI color, or an RGB color.

        Returns:
            A new Style with the background color set.
        """
        return self.background(color=self.profile.color(color))

    def foreground(self, *, color: Color) -> Self:
        """Set the foreground color of the text.

        Args:
            color: The color value to set the foreground to. This can be a hex value, an ANSI color, or an RGB color.

        Returns:
            A new Style with the foreground color set.
        """
        match color:
            case .ascii():
                return self.copy()
            case _:
                return self.add_style(color.sequence[is_background=False]())

    @always_inline
    def foreground(self, color: UInt32) -> Self:
        """Shorthand for using the style profile to set the foreground color of the text.

        Args:
            color: The color value to set the foreground to. This can be a hex value, an ANSI color, or an RGB color.

        Returns:
            A new Style with the foreground color set.
        """
        return self.foreground(color=self.profile.color(color))

    @always_inline
    def black(self) -> Self:
        """Set the foreground color to ANSI standard black (ANSI 0).

        Returns:
            A new Style with the foreground color set to standard black.
        """
        return self.add_style(SGR.BLACK_FOREGROUND_COLOR)

    @always_inline
    def black_background(self) -> Self:
        """Set the background color to ANSI black (ANSI 0).

        Returns:
            A new Style with the background color set to black.
        """
        return self.add_style(SGR.BLACK_BACKGROUND_COLOR)

    @always_inline
    def dark_red(self) -> Self:
        """Set the foreground color to ANSI standard red (ANSI 1).

        Returns:
            A new Style with the foreground color set to standard red.
        """
        return self.add_style(SGR.RED_FOREGROUND_COLOR)

    @always_inline
    def dark_red_background(self) -> Self:
        """Set the background color to ANSI standard red (ANSI 1).

        Returns:
            A new Style with the background color set to standard red.
        """
        return self.add_style(SGR.RED_BACKGROUND_COLOR)

    @always_inline
    def dark_green(self) -> Self:
        """Set the foreground color to ANSI standard green (ANSI 2).

        Returns:
            A new Style with the foreground color set to standard green.
        """
        return self.add_style(SGR.GREEN_FOREGROUND_COLOR)

    @always_inline
    def dark_green_background(self) -> Self:
        """Set the background color to ANSI standard green (ANSI 2).

        Returns:
            A new Style with the background color set to standard green.
        """
        return self.add_style(SGR.GREEN_BACKGROUND_COLOR)

    @always_inline
    def dark_yellow(self) -> Self:
        """Set the foreground color to ANSI standard yellow (ANSI 3).

        Returns:
            A new Style with the foreground color set to standard yellow.
        """
        return self.add_style(SGR.YELLOW_FOREGROUND_COLOR)

    @always_inline
    def dark_yellow_background(self) -> Self:
        """Set the background color to ANSI standard yellow (ANSI 3).

        Returns:
            A new Style with the background color set to standard yellow.
        """
        return self.add_style(SGR.YELLOW_BACKGROUND_COLOR)

    @always_inline
    def navy(self) -> Self:
        """Set the foreground color to ANSI standard blue (ANSI 4).

        Returns:
            A new Style with the foreground color set to standard blue.
        """
        return self.add_style(SGR.BLUE_FOREGROUND_COLOR)

    @always_inline
    def navy_background(self) -> Self:
        """Set the background color to ANSI standard blue (ANSI 4).

        Returns:
            A new Style with the background color set to standard blue.
        """
        return self.add_style(SGR.BLUE_BACKGROUND_COLOR)

    @always_inline
    def purple(self) -> Self:
        """Set the foreground color to ANSI standard magenta (ANSI 5).

        Returns:
            A new Style with the foreground color set to standard magenta.
        """
        return self.add_style(SGR.MAGENTA_FOREGROUND_COLOR)

    @always_inline
    def purple_background(self) -> Self:
        """Set the background color to ANSI standard magenta (ANSI 5).

        Returns:
            A new Style with the background color set to standard magenta.
        """
        return self.add_style(SGR.MAGENTA_BACKGROUND_COLOR)

    @always_inline
    def teal(self) -> Self:
        """Set the foreground color to ANSI standard cyan (ANSI 6).

        Returns:
            A new Style with the foreground color set to standard cyan.
        """
        return self.add_style(SGR.CYAN_FOREGROUND_COLOR)

    @always_inline
    def teal_background(self) -> Self:
        """Set the background color to ANSI standard cyan (ANSI 6).

        Returns:
            A new Style with the background color set to standard cyan.
        """
        return self.add_style(SGR.CYAN_BACKGROUND_COLOR)

    @always_inline
    def light_gray(self) -> Self:
        """Set the foreground color to ANSI white (ANSI 7).

        Returns:
            A new Style with the foreground color set to white.
        """
        return self.add_style(SGR.WHITE_FOREGROUND_COLOR)

    @always_inline
    def light_gray_background(self) -> Self:
        """Set the background color to ANSI white (ANSI 7).

        Returns:
            A new Style with the background color set to white.
        """
        return self.add_style(SGR.WHITE_BACKGROUND_COLOR)

    @always_inline
    def dark_gray(self) -> Self:
        """Set the foreground color to ANSI dark gray (ANSI 8).

        Returns:
            A new Style with the foreground color set to dark gray.
        """
        return self.add_style(SGR.BRIGHT_BLACK_FOREGROUND_COLOR)

    @always_inline
    def dark_gray_background(self) -> Self:
        """Set the background color to ANSI dark gray (ANSI 8).

        Returns:
            A new Style with the background color set to dark gray.
        """
        return self.add_style(SGR.BRIGHT_BLACK_BACKGROUND_COLOR)

    @always_inline
    def red(self) -> Self:
        """Set the foreground color to ANSI high intensity red (ANSI 9).

        Returns:
            A new Style with the foreground color set to high intensity red.
        """
        return self.add_style(SGR.BRIGHT_RED_FOREGROUND_COLOR)

    @always_inline
    def red_background(self) -> Self:
        """Set the background color to ANSI high intensity red (ANSI 9).

        Returns:
            A new Style with the background color set to high intensity red.
        """
        return self.add_style(SGR.BRIGHT_RED_BACKGROUND_COLOR)

    @always_inline
    def green(self) -> Self:
        """Set the foreground color to ANSI high intensity green (ANSI 10).

        Returns:
            A new Style with the foreground color set to high intensity green.
        """
        return self.add_style(SGR.BRIGHT_GREEN_FOREGROUND_COLOR)

    @always_inline
    def green_background(self) -> Self:
        """Set the background color to ANSI high intensity green (ANSI 10).

        Returns:
            A new Style with the background color set to high intensity green.
        """
        return self.add_style(SGR.BRIGHT_GREEN_BACKGROUND_COLOR)

    @always_inline
    def yellow(self) -> Self:
        """Set the foreground color to ANSI high intensity yellow (ANSI 11).

        Returns:
            A new Style with the foreground color set to high intensity yellow.
        """
        return self.add_style(SGR.BRIGHT_YELLOW_FOREGROUND_COLOR)

    @always_inline
    def yellow_background(self) -> Self:
        """Set the background color to ANSI high intensity yellow (ANSI 11).

        Returns:
            A new Style with the background color set to high intensity yellow.
        """
        return self.add_style(SGR.BRIGHT_YELLOW_BACKGROUND_COLOR)

    @always_inline
    def blue(self) -> Self:
        """Set the foreground color to ANSI high intensity blue (ANSI 12).

        Returns:
            A new Style with the foreground color set to high intensity blue.
        """
        return self.add_style(SGR.BRIGHT_BLUE_FOREGROUND_COLOR)

    @always_inline
    def blue_background(self) -> Self:
        """Set the background color to ANSI high intensity blue (ANSI 12).

        Returns:
            A new Style with the background color set to high intensity blue.
        """
        return self.add_style(SGR.BRIGHT_BLUE_BACKGROUND_COLOR)

    @always_inline
    def magenta(self) -> Self:
        """Set the foreground color to ANSI high intensity magenta (ANSI 13).

        Returns:
            A new Style with the foreground color set to high intensity magenta.
        """
        return self.add_style(SGR.BRIGHT_MAGENTA_FOREGROUND_COLOR)

    @always_inline
    def magenta_background(self) -> Self:
        """Set the background color to ANSI high intensity magenta (ANSI 13).

        Returns:
            A new Style with the background color set to high intensity magenta.
        """
        return self.add_style(SGR.BRIGHT_MAGENTA_BACKGROUND_COLOR)

    @always_inline
    def cyan(self) -> Self:
        """Set the foreground color to ANSI high intensity cyan (ANSI 14).

        Returns:
            A new Style with the foreground color set to high intensity cyan.
        """
        return self.add_style(SGR.BRIGHT_CYAN_FOREGROUND_COLOR)

    @always_inline
    def cyan_background(self) -> Self:
        """Set the background color to ANSI high intensity cyan (ANSI 14).

        Returns:
            A new Style with the background color set to high intensity cyan.
        """
        return self.add_style(SGR.BRIGHT_CYAN_BACKGROUND_COLOR)

    @always_inline
    def white(self) -> Self:
        """Set the foreground color to ANSI high intensity white (ANSI 15).

        Returns:
            A new Style with the foreground color set to high intensity white.
        """
        return self.add_style(SGR.BRIGHT_WHITE_FOREGROUND_COLOR)

    @always_inline
    def white_background(self) -> Self:
        """Set the background color to ANSI high intensity white (ANSI 15).

        Returns:
            A new Style with the background color set to high intensity white.
        """
        return self.add_style(SGR.BRIGHT_WHITE_BACKGROUND_COLOR)

    def render[T: Writable, //](self, text: T) -> String:
        """Renders text with the styles applied to it.

        Parameters:
            T: The type of the text object.

        Args:
            text: The text to render with the styles applied.

        Returns:
            The text with the styles applied.
        """
        if not self.styles:
            return String(text)

        match self.profile:
            case .ascii:
                return String(text)
            case _:
                return String(CSI, self.styles, "m", text, RESET_STYLE)

    def render[T: Writable, W: Writer, //](self, text: T, mut writer: W):
        """Renders text with the styles applied to it.

        Parameters:
            T: The type of the text object.
            W: The type of the writer object.

        Args:
            text: The text to render with the styles applied.
            writer: The `Writer` to write the rendered text to.
        """
        match self.profile:
            case .ascii:
                return writer.write(text)
            case _:
                if not self.styles:
                    return writer.write(text)
                return writer.write(CSI, self.styles, "m", text, RESET_STYLE)

    def render_many[*Ts: Writable](self, *text: *Ts, sep: StringSpan = " ") -> String:
        """Renders text with the styles applied to it.

        The writable objects are concatendated together with `sep` in between them,
        and the styles are applied to the resulting string.

        Parameters:
            Ts: The types of the text objects.

        Args:
            text: The writable objects to render with the styles applied.
            sep: The separator to use between the text objects. Defaults to a single space.

        Returns:
            The text with the styles applied.
        """
        var result = String(capacity_bytes=128)
        comptime for i in range(text.__len__()):
            result.write(text[i])
            if sep and i != len(text) - 1:
                result.write(sep)

        if not self.styles:
            return result^

        match self.profile:
            case .ascii:
                return result^
            case _:
                return String(CSI, self.styles, "m", result, RESET_STYLE)

    def render_many[W: Writer, *Ts: Writable](self, *text: *Ts, mut writer: W, sep: StringSpan = " "):
        """Renders text with the styles applied to it.

        Parameters:
            W: The type of the writer object.
            Ts: The types of the text objects.

        Args:
            text: The writable objects to render with the styles applied.
            writer: The `Writer` to write the rendered text to.
            sep: The separator to use between the text objects. Defaults to a single space.
        """

        def write_text[*Ts: Writable](mut writer: W, *text: *Ts, sep: StringSpan):
            comptime for i in range(text.__len__()):
                writer.write(text[i])
                if sep and i != len(text) - 1:
                    writer.write(sep)

        if not self.styles:
            write_text(writer, *text, sep=sep)
            return

        match self.profile:
            case .ascii:
                write_text(writer, *text, sep=sep)
                return
            case _:
                writer.write(CSI, self.styles, "m")
                comptime for i in range(text.__len__()):
                    writer.write(text[i])
                    if sep and i != len(text) - 1:
                        writer.write(sep)
                writer.write(RESET_STYLE)
