# GLF90W

&nbsp;&nbsp; *"Because why not."*

---

## Introduction

GLF90W provides complete Fortran bindings for the [GLFW](https://www.glfw.org) C library version 3.4+.

It is made so that users already accustomed to the C library can
straightforwardly start writing equivalent Fortran code using the binding, with
a few exceptions meant to better fit the Fortran programming style.

It almost entirely hides the C-interoperability part so that the user should not
have to worry about using the `iso_c_binding` module for most practical cases.
Only [custom allocator callbacks](https://www.glfw.org/docs/latest/intro_guide.html#init_allocator)
and user-pointer-related functions (`glfwSet*UserPointer` and
`glfwGet*UserPointer`) still require the user to provide or handle `type(c_ptr)` inputs.
This is because custom allocators should probably be written in C anyway,
and user pointers are meant to give the user as much freedom as possible, which
is harder to achieve in Fortran due to its more limiting type system.

I started this project initially as a challenge to get comfortable with the Fortran language.
I use it and maintain it in my free time and for personal projects, but I
believe most features have been tested by now.
Consequently, if you have any request, suggestion for improvements, or if you found something that does not behave as expected, you are
invited to open a [github issue](https://github.com/gadjalin/glf90w/issues) or a [pull request](https://github.com/gadjalin/glf90w/pulls).
It is very welcome!

Table of Contents
=================

* [GLF90W](#glf90w)
   * [Introduction](#introduction)
   * [Compilation](#compilation)
      * [Fortran 2023 compatibility](#fortran-2023-compatibility)
      * [Fortran 2018 compatibility](#fortran-2018-compatibility)
   * [Usage](#usage)
      * [Opaque pointers and window objects](#opaque-pointers-and-window-objects)
      * [Logicals and Success/Failure return values](#logicals-and-successfailure-return-values)
      * [Pointer arguments](#pointer-arguments)
      * [Arrays and unsigned types](#arrays-and-unsigned-types)
      * [Images and gamma ramps](#images-and-gamma-ramps)
      * [Strings](#strings)
      * [Callbacks](#callbacks)
   * [Contact](#contact)
   * [Licence](#licence)

## Compilation

This project uses CMake to compile.
The only requirements are a Fortran compiler supporting the 2018 standard
(and including a preprocessor), CMake, and a Python 3 interpreter (used at build
time to generate the GLFW constants from `glfw3.h`).
However, this repository includes GLFW as a submodule ([version 3.4](https://github.com/glfw/glfw/commits/3.4))
so that it may be compiled together with GLF90W.
Please refer to the [GLFW documentation](https://www.glfw.org/docs/latest/compile.html) for information about
GLFW's dependencies before compiling.

Because the Fortran language is not ABI compatible (and I will not provide
precompiled binaries for every platform and compiler version imaginable), it is
usually required to compile every project and their dependencies using the same
compiler and compiler version. This is especially true for libraries that must
provide their module (.mod) files as well.
For the C language, on the other hand, being ABI compatible, it is technically not
required to compile the base GLFW library yourself to link GLF90W.
However, it is recommended as the CMake script is based on this assumption.

The first step is to clone this repository:
```
git clone --recurse-submodules https://github.com/gadjalin/glf90w.git
```
This will also initialise the GLFW submodule.

You can then use CMake to compile GLF90W, e.g. on macOS and Linux:
```
cd glf90w
cmake -DBUILD_SHARED_LIBS=OFF -B bin
cmake --build bin
```
It is usually recommended to build a static library by setting the CMake `BUILD_SHARED_LIBS` variable to `OFF`.
In the same way, you can also set the `CMAKE_BUILD_TYPE` variable to `Debug` to build a debug version (minimal compiler optimisation and debug symbols).
By default, `BUILD_SHARED_LIBS` is `OFF` and `CMAKE_BUILD_TYPE` is `Release` (full compiler optimisation and no debug symbols).

On Windows, the exact process may vary depending on your environment. You may
use tools like Visual Studio Code, MinGW, and others, such as CMake GUI.

The example programs in the [examples](examples) directory are built along with
GLF90W when it is the top-level CMake project, and can be found in `<build_dir>/examples`.

Finally, you may include GLF90W as a build step in your own projects' CMake scripts by adding it as a subdirectory:
```
ADD_SUBDIRECTORY(path_to_glf90w)
...
TARGET_LINK_LIBRARIES(... glf90w::glf90w ...)
```

Alternatively, GLF90W can be installed together with GLFW, e.g.
```
cmake -DCMAKE_INSTALL_PREFIX=path_to_install -B bin
cmake --build bin
cmake --install bin
```
This installs the libraries, the `glf90w.mod` module file (in `include/glf90w`), and
CMake package files. Other projects can then use it with:
```
FIND_PACKAGE(glf90w REQUIRED)
...
TARGET_LINK_LIBRARIES(... glf90w::glf90w ...)
```
and `-DCMAKE_PREFIX_PATH=path_to_install` if GLF90W was not installed in a standard location.
But remember what I said about using the same Fortran compiler (at least same
vendor) for your project as for when compiling GLF90W.

Installation can be disabled with the `GLF90W_INSTALL` option (and `GLFW_INSTALL` for GLFW).

### Fortran 2023 compatibility

The Fortran 2023 standard introduced two new intrinsic routines to the
`iso_c_binding` module to deal with C-interoperability. Those are `f_c_string`
and `c_f_strpointer`, used to convert Fortran strings to C, null-terminated
strings, and back from a C `char const*` to a Fortran `character` scalar, respectively.

GLF90W implements its own, (supposedly) standard-compliant, versions of these functions for backward compatibility
with older standards, but these can be deactivated in case the intrinsic ones
are desired.
Because some compilers do not yet fully support this standard, the two routines
can be deactivated separately using CMake options (both `OFF` by default):

 - `GLF90W_USE_INTRINSIC_F_C_STRING` deactivates the custom `f_c_string`
implementation (and relies on the intrinsic).
 - `GLF90W_USE_INTRINSIC_C_F_STRPOINTER` deactivates the custom `c_f_strpointer`
implementation (and relies on the intrinsic).

For example:
```
cmake -DGLF90W_USE_INTRINSIC_F_C_STRING=ON -DGLF90W_USE_INTRINSIC_C_F_STRPOINTER=ON -B bin
```
Enabling either option compiles GLF90W against the Fortran 2023 standard
(`-std=f2023` with gfortran, which requires a compiler that supports it),
instead of the Fortran 2018 standard used by default.

### Fortran 2018 compatibility

The library only uses one features of the 2018 standard:
 - `optional` dummy arguments in `bind(C)` interfaces.

However, this feature was already supported by some compilers as part of
TS29113, and you may find that the code compiles even without explicit Fortran
2018 support.
If support for an earlier standard (e.g. Fortran 2008) is requested, I may
backport the code.

## Usage

GLF90W is made so that essential knowledge of the Fortran language and the
official [GLFW C Documentation](https://www.glfw.org/docs/latest/) should
mostly be enough to figure out how to do things.

A basic working example is given [here](examples/simple_window.F90) to reflect
[this simple C example](https://www.glfw.org/documentation.html).

There are however a few subtleties, introduced as a consequence of Fortran not
being C, that deserve a clear explanation for the unconfident user.

### Opaque pointers and window objects

GLFW uses a few opaque pointer types such as `GLFWwindow`, `GLFWmonitor`, etc.
so that the user does not have to worry about the actual, platform-dependent
implementation.
Creating a window in C looks like this:
```c
GLFWwindow* window = glfwCreateWindow(...);
if (!window)
{
    // Error
    return -1;
}
```
and the user can check if things went well by testing if the `window`
pointer is not null.

However, Fortran pointers work quite differently the C pointers.
The equivalent Fortran code looks like this:
```fortran
type(GLFWwindow) :: window

window = glfwCreateWindow(...)
if (.not. associated(window)) then
    ! Error
    stop -1
end if
```
The catch is that the `GLFWwindow` type still acts as an opaque type and can be
tested with the Fortran pointer semantic, reproducing the C logic, but is not declared using
the `pointer` attribute. This can be confusing, however, it also simplifies
the syntax and makes it more natural (removing the pointer assignment `=>`).

Two handles of the same type can also be compared with `==` and `/=`, which
compare the underlying C pointers, as in C:
```fortran
if (glfwGetWindowMonitor(window) == glfwGetPrimaryMonitor()) then
    ! Full screen on the primary monitor
end if
```

Under the hood, opaque types such as `GLFWmonitor` contain a `type(c_ptr)`
component that is the actual C `GLFWmonitor*` handle, which can be accessed
using for example `monitor % handle`, if need be.
Note that the `GLFWwindow` type is slightly more complicated as all created windows must
be tracked for their associated callbacks.
The `type(c_ptr)` handle can instead be obtained through the GLF90W-specific function `glf90wGetWindowHandle(window)`
(`c_null_ptr` for an empty window).

In programs mixing Fortran and C code, a window created with the GLF90W
`glfwCreateWindow` belongs to GLF90W: the C handle can be used freely from C,
but C code must not set the callbacks or user pointer for this window.
GLF90W uses GLFW's window user pointer internally to
find the Fortran callbacks of each window, and the Fortran `glfwSetWindowUserPointer`
and `glfwGetWindowUserPointer` store the user pointer separately.

Unlike in GLFW, `glfwGetCurrentContext` is not safe to call from another thread
while the main thread creates or destroys windows, as it searches the list of GLF90W windows.

### Logicals and Success/Failure return values

The C language does not have a (explicit) `bool` type as in C++, and uses integers instead.
But Fortran has a much appreciated `logical` type.
As a consequence, there are a couple of GLFW functions that return or take
variables meant to be treated as booleans (with the `GLFW_FALSE` and
`GLFW_TRUE` constants).
GLF90W makes use of the `logical` type instead, so that functions like
`glfwWindowShouldClose` can naturally be included in `if` statements.

This is not true for every function that returns GLFW_FALSE/TRUE
Routines whose return value is meant to indicate success or failure instead use the
"Fortranic" `ierr` optional argument.
Practically, the `glfwInit`, `glfwUpdateGamepadMappings`, and
`glfwGetGamepadState` do not return a value, but are instead `subroutine`s
taking an optional `ierr` integer parameter.
If the user decides not to ignore this value, the idiom is as follows
```fortran
call glfwInit(ierr)
if (ierr /= 0) then
    ! Error
    stop -1
end if
```

### Pointer arguments

In the same fashion, the C language is what is known as a pass-by-value
language, whereas Fortran is pass-by-reference.
This means that where the Fortran language can use subroutines and the `intent(out)`
attribute to return values to the user through one of the routine's input
arguments, the C language must ask the user for pointers.
On the other hand, this means that the output can be ignored by passing `NULL`
to the C function (assuming it can handle this case), whereas something must be
passed to the Fortran routine, unless the dummy argument is marked as `optional`.

There are a few GLFW functions that rely on this mechanic to return multiple
values to the user. For example `glfwGetCursorPos` takes two `double*` to store
the result, but these can be ignored by passing `NULL`.
To mimic this behaviour and allow the user to ignore certain return arguments, the
arguments in question are marked as `optional` in the Fortran binding, so that
doing:
```fortran
call glfwGetCursorPos(window, ypos=y)
```
is equivalent to the following C code:
```c
glfwGetCursorPos(window, NULL, y);
```

This logic applies to function pointers as well, where the `glfwSet*Callback`
collection of functions can take a `NULL` function pointer to reset a callback, in which
case the Fortran binding marks it as optional in the same way, so
that:
```fortran
call glfwSetWindowCloseCallback(window)
```
will deactivate the window close callback for this window as the following C
code would:
```c
glfwSetWindowCloseCallback(window, NULL);
```

Callback-related routines such as this also have the ability to return a
pointer to the previously used user callback. This case is discussed a [little
further](#callbacks).

User pointers are kept as `type(c_ptr)` for windows, monitors and joysticks alike,
so `iso_c_binding` is needed to set and retrieve them.
The data must have the `target` (or `pointer`) attribute and must outlive its use, as GLF90W only stores its address:
```fortran
use, intrinsic :: iso_c_binding
type(my_state), target  :: state
type(my_state), pointer :: p
...
call glfwSetWindowUserPointer(window, c_loc(state))
...
call c_f_pointer(glfwGetWindowUserPointer(window), p)
```

### Arrays and unsigned types

Some functions take or return arrays (in the form of C pointers), such as
`float const* glfwGetJoystickAxes(int jid, int* count)`.
Such functions usually take additional arguments (here the `count` argument) to specify the size of the array.
Because the Fortran array and pointer semantics are vastly different from the C
ones, the user can either use a `pointer` and the pointer assignment `=>`, or
make a copy by using a normal assignment on a non-pointer variable, i.e
```fortran
real(kind=real32), dimension(:), pointer :: axes
axes => glfwGetJoystickAxes(jid)
! vs
real(kind=real32), dimension(:), allocatable :: axes
axes = glfwGetJoystickAxes(jid)
```
in either case, a `count` argument is not necessary as it can be obtained by
doing `size(axes)` instead.

The button and hat states returned by `glfwGetJoystickButtons` and
`glfwGetJoystickHats`, as well as the `buttons` component of
`GLFWgamepadstate`, are `unsigned char` in C, which roughly
becomes `integer(kind=c_signed_char)` in Fortran.
This way, they can be compared directly with the GLFW constants:
```fortran
integer(kind=c_signed_char), dimension(:), pointer :: buttons
buttons => glfwGetJoystickButtons(jid)
if (buttons(1) == GLFW_PRESS) then
    ! ...
end if
```
However, bit manipulation require both arguments to be of the same kind,
and a conversion is required:
```fortran
integer(kind=c_signed_char), dimension(:), pointer :: hats
hats => glfwGetJoystickHats(jid)
if (iand(int(hats(1), kind=c_int), GLFW_HAT_UP) /= 0) then
    ! ...
end if
```

Unlike these arrays, the `buttons` and `axes` arrays of `GLFWgamepadstate` start at index 0,
so that they can be indexed directly with the `GLFW_GAMEPAD_BUTTON_*` and `GLFW_GAMEPAD_AXIS_*` constants:
```fortran
type(GLFWgamepadstate) :: state
call glfwGetGamepadState(jid, state)
if (state%buttons(GLFW_GAMEPAD_BUTTON_A) == GLFW_PRESS) then
    ! ...
end if
x = state%axes(GLFW_GAMEPAD_AXIS_LEFT_X)
```

### Images and gamma ramps

The `GLFWimage` and `GLFWgammaramp` C structures hold pointers to arrays of
`unsigned char` and `unsigned short`, which Fortran does not support (unfortunately).
GLF90W replaces them with Fortran types holding allocatable arrays, which are
converted to the C structures when passed to GLFW. This is fine because GLFW
copies everything.

A `GLFWimage` holds RGBA pixels with values from 0 to 255.
Then `pixels(:, x, y)` is the pixel at `(x, y)`, starting from the top-left corner.
Images can be created from a default `integer` array with the same shape and values from 0 to 255,
or from a C pointer to existing RGBA data, which is copied:
```fortran
integer, dimension(4, 16, 16) :: rgba
type(GLFWimage) :: image
...
rgba(:, x, y) = [255, 128, 0, 255] ! Opaque orange
image = GLFWimage(rgba)
call glfwSetWindowIcon(window, [image]) ! Several sizes may be given: [image16, image32, ...]
cursor = glfwCreateCursor(image, 0, 0)
...
image = GLFWimage(width, height, c_pixels) ! Copies 4*width*height bytes from a type(c_ptr)
```
The pixels are stored as `integer(kind=c_signed_char)`, so Fortran may report negative numbers,
but the bit representation is right.
The elemental functions `to_uchar` and `from_uchar` convert between default integers
from 0 to 255 and `integer(kind=c_signed_char)`:
```fortran
rgba = from_uchar(image%pixels)        ! Values from 0 to 255
image%pixels(4, :, :) = to_uchar(128)  ! Half-transparent
```
The same applies to `to_ushort` and `from_ushort` for `unsigned short` (0 to 65535 and `integer(kind=c_short)`),
although `GLFWgammaramp` already does this conversion for you.

A `GLFWgammaramp` holds the `red`, `green` and `blue` arrays, of the same size, with values from 0 to 65535.
`glfwGetGammaRamp` returns a copy of the current ramp, with unallocated arrays if GLFW
returns `NULL`:
```fortran
type(GLFWgammaramp) :: ramp
...
ramp = glfwGetGammaRamp(monitor)
if (allocated(ramp%red)) then
    ramp%red = 65535 - ramp%red ! Invert the red channel
    call glfwSetGammaRamp(monitor, ramp)
end if
...
ramp = GLFWgammaramp(red = r, green = g, blue = b) ! Or build one from integer arrays
```

### Strings

Again, C strings work very differently from the Fortran `character` type.
Fortunately, GLF90W takes care of the conversion for you.

As such, it should be noted that functions taking strings as input, such as
`glfwCreateWindow` or `glfwWindowHintString`, must make copies of the Fortran
strings before passing them to the C code. This is however not true for
functions returning strings.

GLFW functions always handle strings using pointers, as is usually done in C.
For this reason, it is specified in the official documentation when those are pointers to static strings (not dynamically allocated),
or are pointers to memory whose allocation is handled by GLFW, and that the user
should not `free`, or use out of their defined scope.
The corresponding Fortran GLF90W routines do not make copies of these strings,
and use them as C pointers, simply casting them to Fortran pointers in
the appropriate way.

However, the user on the Fortran side is not enforced to use pointers. Using an
allocatable Fortran string to retrieve the return value of a GLF90W routine
will allocate a new string and make a copy of the returned one:
```fortran
type(GLFWwindow) :: window
character(len=:), allocatable :: title
...
title = glfwGetWindowTitle(window) ! Normal assignment to an allocatable scalar copies the returned string!
```

If the user does not wish to make a copy, then a
`pointer` variable and pointer assignment must be used:
```fortran
character(len=:), pointer :: version
...
version => glfwGetVersionString() ! Pointer assignment to a pointer variable retrieves the original GLFW pointer
```

### Callbacks

GLFW provides the user with callback facilities to handle events such as
internal errors, keyboard interactions or context changes. The user-provided callback 
routines must match a certain signature for this to work.

GLF90W introduces callback wrappers to handle the C-interoperability with GLFW,
such as string conversions and the pass-by-value-pass-by-reference extravaganza.
This way, the user may provide plain Fortran callback routines and not have to
worry about the fact that GLFW will call them with C standards, while still
matching the signature expected by the C code, with a mostly straightforward
translation to Fortran.

The expected signatures for the callback routines can be found in the GLFW
Documentation for the C language, and the translation to Fortran should be straightforward for most of them
(`char const*` becomes `character(*)`, `GLFWwindow*` becomes `type(GLFWwindow)`, etc).
However, some Fortran interfaces, such as `GLFWcursorenterfun` use the `logical`
type where this is, well, logical.
Also note that `GLFWscrollfun` for the mouse scroll callback takes `double`s!

The exact expected Fortran interfaces can be found in the [glf90w.F90](src/glf90w.F90)
file, in the "GLF90W API abstract interfaces" section.

This is an example of setting a callback for the mouse scroll event
```fortran
program
    ! The GLFWscrollfun signature takes doubles!
    use, intrinsic :: iso_fortran_env, only: real64
    use glf90w

    ...
    call glfwSetScrollCallback(window, mouse_scroll)
    ...

    contains

        subroutine mouse_scroll(window, xoffset, yoffset)
            implicit none
            type(GLFWwindow), intent(in) :: window
            real(kind=real64), intent(in) :: xoffset, yoffset

            write (6, '(A)') 'Mouse scrolled!'
        end subroutine mouse_scroll

end program
```

Also note that the `GLFWdropfun` callback takes an array of assumed-length
strings as input, and does not take a `path_count` argument as this is
implicitly given by a call to `size(paths)`.
The paths are copied into this input array, which is only valid during the call.
Then, all character strings in the array have the same length, given by `len(paths)`, due to Fortran
limitations, and correspond to the length of the longest string found in the
array. So remember to `trim` when manipulating these strings.

Lastly, each routine in the `glfwSet*Callback` collection can return a pointer
to the routine that was previously being used for this callback, or `NULL` if it was not set.
In C, this pointer is the return value and can easily be ignored.
In Fortran, `function`s cannot be `call`ed (in principle),
and that would make it cumbersome to have to perform an assignment each time a
callback is set.
To palliate this, the `glfwSet*Callback` family of routines are defined as
`subroutine`s and take an additional, optional, intent(out) argument that will
be filled with a pointer to the previous callback if present.

To reset a callback, simply don't pass one, as shown in [the previous
section](#pointer-arguments).

Callbacks can be re-entered: For example, calling
`glfwSetWindowSize` from inside a window size callback fires that same size
callback again before the first call has returned. All GLF90W routines and
callback wrappers are declared `recursive` to support this.
User-defined callback routines must be declared `recursive` as well:
```fortran
recursive subroutine on_window_size(window, width, height)
    type(GLFWwindow),    intent(in) :: window
    integer(kind=c_int), intent(in) :: width, height

    if (width < 200) call glfwSetWindowSize(window, 200, height) ! re-enters on_window_size
end subroutine on_window_size
```

GLF90W keeps a procedure pointer to each callback routine until it is replaced or reset,
so the routine must remain valid for as long as it is set. Callbacks should therefore be
module procedures, external procedures, or internal procedures of the main program.
An internal procedure of a subroutine or function becomes invalid as soon as the host returns:
```fortran
subroutine foo(window)
    type(GLFWwindow), intent(in) :: window
    call glfwSetKeyCallback(window, on_key) ! Wrong: on_key is invalid once foo returns
contains
    subroutine on_key(window, key, scancode, action, mods)
        ...
    end subroutine on_key
end subroutine foo
```
Some example codes show how callbacks can be used:
 - The [simple_window.F90 example](examples/simple_window.F90) shows how to open a simple window
   and setup an error and key callback.
 - The [events.F90 example](examples/events.F90) hooks every available callback and prints its arguments.
 - The [joysticks.F90 example](examples/joysticks.F90) prints joystick connections and the state of
   each joystick (axes, buttons, hats and gamepad state).
 - The [icon.F90 example](examples/icon.F90) sets a generated window icon using `GLFWimage`.
 - The [cursor.F90 example](examples/cursor.F90) shows the standard and custom cursors and the cursor input modes.
 - The [gamma.F90 example](examples/gamma.F90) changes the gamma of the primary monitor using `glfwSetGamma`
   and `GLFWgammaramp`.

## Contact

If you have any suggestion, request, found a bug, or have an improvement to submit,
please file an [issue](https://github.com/gadjalin/glf90w/issues) or [pull request](https://github.com/gadjalin/glf90w/pulls) accordingly.

This binding is maintained by [Gaétan J.A.M. Jalin](https://github.com/gadjalin/).

## Licence

zlib, same as [GLFW](https://www.glfw.org) (See [LICENCE](LICENCE) file)

