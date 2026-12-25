lsb(1)

# NAME

lsb, tree - list directory contents

# SYNOPSIS

*lsb* [options...] [path...]

*tree* [options...] [path...]

# DESCRIPTION

lsb is an implementation of ls(1) for Linux. If there is no path, it lists the
working directory. A path can be a directory or a file.

Names are in natural order: "file2" comes before "file10". Case and white space
do not count. Directories come first.

If the output is a terminal, lsb prints columns with colors, icons and
hyperlinks. If not, it prints one name on each line.

If the locale does not specify UTF-8, lsb uses ASCII tree guides and omits
icons and hyperlinks. The first nonempty value of *LC_ALL*, *LC_CTYPE* or
*LANG* selects the locale. This does not change file names.

If *TERM* is dumb, unknown, vt100, vt102 or vt220, or is unset on a terminal,
lsb also uses ASCII guides and omits colors, icons and hyperlinks. On the
Linux console (*TERM* is linux), lsb omits icons and hyperlinks. Explicit
*always* and *never* options override the automatic settings.

The *tree* command is equivalent to *lsb --tree*.

# OPTIONS

*-1*, *--oneline*
	Print entries one per line

*-a*, *--all*
	Show files that start with a dot (ASCII 0x2E)

*-A*, *--almost-all*
	Like --all, but skips implicit "." and ".." directories

*-C*, *--columns*
	Print the output in columns

*--color=WHEN*
	When to use colors (always, auto, never)

*--group-directories-first*
	Print all directories before printing regular files. This is the default.
	To stop it, use *--group-directories-first=false*.

*--help*
	Print the help menu and exit

*--hyperlinks=WHEN*
	When to use OSC 8 hyperlinks (always, auto, never)

*--icons=WHEN*
	When to display icons (always, auto, never)

*-l*, *--long*
	Display extended file metadata. The metadata of a symbolic link is the
	metadata of its target. If the modification time is more than one year from
	now, the year is in place of the time of day.

*-r*, *--reverse*
	Reverse the sort order

*--summarize*
	In a tree, if a directory has more than 32 visible entries, print their
	count instead of their names. Do not descend into these entries. Count
	hidden entries only with *-a* or *-A*. This is the default on a terminal.

*--no-summarize*
	Show all tree entries up to the selected depth. This is the default if
	the output is a pipe or a file.

*-t*, *--time*
	Sort the entries by modification time, most recent first

*--tree*[=_DEPTH_]
	Show a directory tree. Without _DEPTH_, show all levels. With *--tree=0*,
	show the root and its children. With *--tree=1*, also show grandchildren.
	Do not descend into symbolic links in the tree. With *-a*, show hidden
	entries but omit "." and "..". The tree format overrides *-1*, *-C* and *-l*.
	On a terminal, if access to an entry is denied, the tree shows
	"!  Permission denied" below the name. The ! replaces the branch.
	If the output is a pipe or a file, errors go to standard error instead.

*--version*
	Print the version and exit

# EXIT STATUS

*0*
	lsb read all paths and entries.

*1*
	lsb could not read a path or an entry, an option is not valid, or the output
	failed.

# AUTHORS

lsb is a port of lsr, written by Tim Culverhouse <tim@timculverhouse.com> with
open source contributors. See https://tangled.org/rockorager.dev/lsr.

# SEE ALSO

ls(1), statx(2)
