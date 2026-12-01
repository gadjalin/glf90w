!! ------------------
!!
!! GLF90W (for GLFW 3.4+) - https://github.com/gadjalin/glf90w
!! Fortran 2018+ bindings for GLFW
!!
!! ------------------
!! glf90w.F90
!! 25 Feb 2024
!! Gaétan J.A.M. Jalin
!! See end of file for complete licence description
!! ------------------

#ifndef GLF90W_USE_INTRINSIC_F_C_STRING
#define f_c_string glf90w_f_c_string
#endif
#ifndef GLF90W_USE_INTRINSIC_C_F_STRPOINTER
#define c_f_strpointer glf90w_c_f_strpointer
#endif

module glf90w
    use, intrinsic :: iso_c_binding

    implicit none
    private
    save


    ! --------------------------------------------------------------------------
    ! GLFW API tokens
    ! --------------------------------------------------------------------------


#include "glf90w_constants.inc"


    ! --------------------------------------------------------------------------
    ! GLF90W API types
    ! --------------------------------------------------------------------------


    public :: associated

    type :: GLF90Wwindow
        private
        type(c_ptr), public :: handle = c_null_ptr
        ! GLF90W owns the C GLFW user pointer to point back to the GLF90Wwindow instance.
        type(c_ptr) :: user_pointer = c_null_ptr
        type(GLF90Wwindow), pointer :: next => null()

        procedure(GLFWwindowposfun),          pointer, nopass :: pos              => null()
        procedure(GLFWwindowsizefun),         pointer, nopass :: size             => null()
        procedure(GLFWwindowclosefun),        pointer, nopass :: close            => null()
        procedure(GLFWwindowrefreshfun),      pointer, nopass :: refresh          => null()
        procedure(GLFWwindowfocusfun),        pointer, nopass :: focus            => null()
        procedure(GLFWwindowiconifyfun),      pointer, nopass :: iconify          => null()
        procedure(GLFWwindowmaximizefun),     pointer, nopass :: maximize         => null()
        procedure(GLFWframebuffersizefun),    pointer, nopass :: framebuffer_size => null()
        procedure(GLFWwindowcontentscalefun), pointer, nopass :: content_scale    => null()
        procedure(GLFWmousebuttonfun),        pointer, nopass :: mouse            => null()
        procedure(GLFWcursorposfun),          pointer, nopass :: cursor_pos       => null()
        procedure(GLFWcursorenterfun),        pointer, nopass :: cursor_enter     => null()
        procedure(GLFWscrollfun),             pointer, nopass :: scroll           => null()
        procedure(GLFWkeyfun),                pointer, nopass :: key              => null()
        procedure(GLFWcharfun),               pointer, nopass :: char             => null()
        procedure(GLFWcharmodsfun),           pointer, nopass :: mods             => null()
        procedure(GLFWdropfun),               pointer, nopass :: drop             => null()
    end type GLF90Wwindow

    interface associated
        module procedure associated_opaque, associated_window
    end interface associated


    ! --------------------------------------------------------------------------
    ! GLFW API types
    ! --------------------------------------------------------------------------


    type, abstract :: c_opaque_ptr
        type(c_ptr) :: handle = c_null_ptr
    end type c_opaque_ptr

    type, bind(C) :: c_GLFWallocator
        type(c_funptr) :: allocate_fn   = c_null_funptr
        type(c_funptr) :: reallocate_fn = c_null_funptr
        type(c_funptr) :: deallocate_fn = c_null_funptr
        type(c_ptr)    :: user          = c_null_ptr
    end type c_GLFWallocator

    type, extends(c_opaque_ptr), public :: GLFWmonitor
    end type GLFWmonitor

    type, public :: GLFWwindow
        private
        type(GLF90Wwindow), pointer :: internal => null()
    end type GLFWwindow

    type, bind(C) :: c_GLFWimage
        integer(kind=c_int) :: width  = 0
        integer(kind=c_int) :: height = 0
        type(c_ptr)         :: pixels = c_null_ptr
    end type c_GLFWimage

    type, bind(C) :: c_GLFWgammaramp
        type(c_ptr)         :: red   = c_null_ptr
        type(c_ptr)         :: green = c_null_ptr
        type(c_ptr)         :: blue  = c_null_ptr
        integer(kind=c_int) :: size  = 0
    end type c_GLFWgammaramp

    type, public :: GLFWgammaramp
        ! Values in 0..65535 (unsigned short in C), all three of the same size
        integer(kind=c_int), dimension(:), allocatable :: red, green, blue
    end type GLFWgammaramp

    type, public :: GLFWimage
        ! Stored as (channels, width, height)
        integer(c_signed_char), dimension(:,:,:), allocatable :: pixels
    end type GLFWimage

    type, extends(c_opaque_ptr), public :: GLFWcursor
    end type GLFWcursor

    type, bind(C), public :: GLFWvidmode
        integer(kind=c_int) :: width
        integer(kind=c_int) :: height
        integer(kind=c_int) :: redBits
        integer(kind=c_int) :: greenBits
        integer(kind=c_int) :: blueBits
        integer(kind=c_int) :: refreshRate
    end type GLFWvidmode

    type, bind(C), public :: GLFWgamepadstate
        ! Indexed from 0 to match the GLFW_GAMEPAD_BUTTON_* and GLFW_GAMEPAD_AXIS_* constants
        ! unsigned char in C. Values are only GLFW_PRESS/GLFW_RELEASE
        integer(kind=c_signed_char), dimension(0:GLFW_GAMEPAD_BUTTON_LAST) :: buttons
        real(kind=c_float),          dimension(0:GLFW_GAMEPAD_AXIS_LAST)   :: axes
    end type GLFWgamepadstate

    type, public :: GLFWallocator
        procedure(GLFWallocatefun),   pointer, nopass :: allocate_fn   => null()
        procedure(GLFWreallocatefun), pointer, nopass :: reallocate_fn => null()
        procedure(GLFWdeallocatefun), pointer, nopass :: deallocate_fn => null()
        type(c_ptr)                                   :: user          =  c_null_ptr
    end type GLFWallocator

    interface GLFWimage
        module procedure glf90wImageFromArray
        module procedure glf90wImageFromPtr
    end interface GLFWimage

    ! Compare the C handles, like C pointers (two empty handles are equal)
    interface operator(==)
        module procedure monitor_equal, window_equal, cursor_equal
    end interface operator(==)

    interface operator(/=)
        module procedure monitor_not_equal, window_not_equal, cursor_not_equal
    end interface operator(/=)

    public :: operator(==), operator(/=)

    ! Conversions between unsigned C values and the signed Fortran kinds holding them
    public :: to_uchar, from_uchar, to_ushort, from_ushort

    public :: &
        ! -- void* (*GLFWallocatefun)(size_t size, void* user)
        GLFWallocatefun, &
        ! -- void* (*GLFWreallocatefun)(void* block, size_t size, void* user)
        GLFWreallocatefun, &
        ! -- void (*GLFWdeallocatefun)(void* block, void* user)
        GLFWdeallocatefun, &
        ! -- void (*GLFWerrorfun)(int error_code, const char* description)
        GLFWerrorfun, &
        ! -- void (*GLFWwindowposfun)(GLFWwindow window, int x, int y)
        GLFWwindowposfun, &
        ! -- void (*GLFWwindowsizefun)(GLFWwindow window, int width, int height)
        GLFWwindowsizefun, &
        ! -- void (*GLFWwindowclosefun)(GLFWwindow window);
        GLFWwindowclosefun, &
        ! -- void (*GLFWwindowrefreshfun)(GLFWwindow window);
        GLFWwindowrefreshfun, &
        ! -- void (*GLFWwindowfocusfun)(GLFWwindow window, int focused);
        GLFWwindowfocusfun, &
        ! -- void (*GLFWwindowiconifyfun)(GLFWwindow window, int iconified);
        GLFWwindowiconifyfun, &
        ! -- void (*GLFWwindowmaximizefun)(GLFWwindow window, int maximized);
        GLFWwindowmaximizefun, &
        ! -- void (*GLFWframebuffersizefun)(GLFWwindow window, int width, int height);
        GLFWframebuffersizefun, &
        ! -- void (*GLFWwindowcontentscalefun)(GLFWwindow window, float xscale, float yscale);
        GLFWwindowcontentscalefun, &
        ! -- void (*GLFWmousebuttonfun)(GLFWwindow window, int button, int action, int mods);
        GLFWmousebuttonfun, &
        ! -- void (*GLFWcursorposfun)(GLFWwindow window, double xpos, double ypos);
        GLFWcursorposfun, &
        ! -- void (*GLFWcursorenterfun)(GLFWwindow window, int entered);
        GLFWcursorenterfun, &
        ! -- void (*GLFWscrollfun)(GLFWwindow window, double xoffset, double yoffset);
        GLFWscrollfun, &
        ! -- void (*GLFWkeyfun)(GLFWwindow window, int key, int scancode, int action, int mods);
        GLFWkeyfun, &
        ! -- void (*GLFWcharfun)(GLFWwindow window, unsigned int codepoint);
        GLFWcharfun, &
        ! -- void (*GLFWcharmodsfun)(GLFWwindow window, unsigned int codepoint, int mods);
        GLFWcharmodsfun, &
        ! -- void (*GLFWdropfun)(GLFWwindow window, int path_count, const char* paths[]);
        GLFWdropfun, &
        ! -- void (*GLFWmonitorfun)(GLFWmonitor monitor, int event)
        GLFWmonitorfun, &
        ! -- void (*GLFWjoystickfun)(int jid, int event)
        GLFWjoystickfun


    ! --------------------------------------------------------------------------
    ! GLF90W API abstract interfaces
    ! --------------------------------------------------------------------------


    abstract interface
        function GLFWallocatefun(blckSize, user) result(blck) bind(C)
            import
            implicit none
            integer(kind=c_size_t), value, intent(in) :: blckSize
            type(c_ptr),            value, intent(in) :: user
            type(c_ptr)                               :: blck
        end function GLFWallocatefun

        function GLFWreallocatefun(blck, blckSize, user) result(reblck) bind(C)
            import
            implicit none
            type(c_ptr),            value, intent(in) :: blck
            integer(kind=c_size_t), value, intent(in) :: blckSize
            type(c_ptr),            value, intent(in) :: user
            type(c_ptr)                               :: reblck
        end function GLFWreallocatefun

        subroutine GLFWdeallocatefun(blck, user) bind(C)
            import
            implicit none
            type(c_ptr), value, intent(in) :: blck
            type(c_ptr), value, intent(in) :: user
        end subroutine GLFWdeallocatefun
    end interface

    abstract interface
        subroutine GLFWerrorfun(error_code, description)
            import
            implicit none
            integer(kind=c_int),           intent(in) :: error_code
            character(len=*, kind=c_char), intent(in) :: description
        end subroutine GLFWerrorfun

        subroutine GLFWwindowposfun(window, x, y)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: x, y
        end subroutine GLFWwindowposfun

        subroutine GLFWwindowsizefun(window, width, height)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: width, height
        end subroutine GLFWwindowsizefun

        subroutine GLFWwindowclosefun(window)
            import
            implicit none
            type(GLFWwindow), intent(in) :: window
        end subroutine GLFWwindowclosefun

        subroutine GLFWwindowrefreshfun(window)
            import
            implicit none
            type(GLFWwindow), intent(in) :: window
        end subroutine GLFWwindowrefreshfun

        subroutine GLFWwindowfocusfun(window, focused)
            import
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: focused
        end subroutine GLFWwindowfocusfun

        subroutine GLFWwindowiconifyfun(window, iconified)
            import
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: iconified
        end subroutine GLFWwindowiconifyfun

        subroutine GLFWwindowmaximizefun(window, maximized)
            import
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: maximized
        end subroutine GLFWwindowmaximizefun

        subroutine GLFWframebuffersizefun(window, width, height)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: width, height
        end subroutine GLFWframebuffersizefun

        subroutine GLFWwindowcontentscalefun(window, xscale, yscale)
            import
            implicit none
            type(GLFWwindow),   intent(in) :: window
            real(kind=c_float), intent(in) :: xscale, yscale
        end subroutine GLFWwindowcontentscalefun

        subroutine GLFWmousebuttonfun(window, button, action, mods)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: button, action, mods
        end subroutine GLFWmousebuttonfun

        subroutine GLFWcursorposfun(window, x, y)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            real(kind=c_double), intent(in) :: x, y
        end subroutine GLFWcursorposfun

        subroutine GLFWcursorenterfun(window, entered)
            import
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: entered
        end subroutine GLFWcursorenterfun

        subroutine GLFWscrollfun(window, xoffset, yoffset)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            real(kind=c_double), intent(in) :: xoffset, yoffset
        end subroutine GLFWscrollfun

        subroutine GLFWkeyfun(window, key, scancode, action, mods)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: key, scancode, action, mods
        end subroutine GLFWkeyfun

        subroutine GLFWcharfun(window, codepoint)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: codepoint ! NOTE This is supposed to be unsigned int
        end subroutine GLFWcharfun

        subroutine GLFWcharmodsfun(window, codepoint, mods)
            import
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: codepoint ! NOTE This is supposed to be unsigned int
            integer(kind=c_int), intent(in) :: mods
        end subroutine GLFWcharmodsfun

        subroutine GLFWdropfun(window, paths)
            import
            implicit none
            type(GLFWwindow),               intent(in) :: window
            character(len=*), dimension(:), intent(in) :: paths
        end subroutine GLFWdropfun

        subroutine GLFWmonitorfun(monitor, event)
            import
            implicit none
            type(GLFWmonitor),   intent(in) :: monitor
            integer(kind=c_int), intent(in) :: event
        end subroutine GLFWmonitorfun

        subroutine GLFWjoystickfun(jid, event)
            import
            implicit none
            integer(kind=c_int), intent(in) :: jid
            integer(kind=c_int), intent(in) :: event
        end subroutine GLFWjoystickfun
    end interface


    ! --------------------------------------------------------------------------
    ! GLF90W callback pointers
    ! --------------------------------------------------------------------------


    procedure(GLFWerrorfun),              pointer :: glf90wErrorCallback              => null()
    procedure(GLFWmonitorfun),            pointer :: glf90wMonitorCallback            => null()
    procedure(GLFWjoystickfun),           pointer :: glf90wJoystickCallback           => null()


    ! --------------------------------------------------------------------------
    ! GLF90W window list
    ! --------------------------------------------------------------------------


    type(GLF90Wwindow), pointer :: window_list_head => null()


    ! --------------------------------------------------------------------------
    ! GLFW API functions
    ! --------------------------------------------------------------------------


    public :: &
        ! -- void glfwInit(int OPTIONAL OUT ierr)
        glfwInit, &
        ! -- void glfwTerminate()
        glfwTerminate, &
        ! -- void glfwInitHint(int IN hint, int IN value)
        glfwInitHint, &
        ! -- void glfwInitAllocator(GLFWallocator IN allocator)
        glfwInitAllocator, &
        ! -- void glfwInitVulkanLoader(PFN_vkGetInstanceProcAddr IN loader)
        glfwInitVulkanLoader, &
        ! -- void glfwGetVersion(int OUT major, int OUT minor, int OUT rev)
        glfwGetVersion, &
        ! -- char POINTER glfwGetVersionString() result(str)
        glfwGetVersionString, &
        ! -- int glfwGetError(char OPTIONAL POINTER OUT description) result(error_code)
        glfwGetError, &
        ! -- void glfwSetErrorCallback(GLFWerrorfun OPTIONAL IN callback,
        !                              GLFWerrorfun POINTER OPTIONAL OUT prev_callback)
        glfwSetErrorCallback, &
        ! -- int glfwGetPlatform() result(platform)
        glfwGetPlatform, &
        ! -- logical glfwPlatformSupported(int IN platform) result(supported)
        glfwPlatformSupported, &
        ! -- GLFWmonitor(:) glfwGetMonitors() result(monitors)
        glfwGetMonitors, &
        ! -- GLFWmonitor glfwGetPrimaryMonitor() result(monitor)
        glfwGetPrimaryMonitor, &
        ! -- void glfwGetMonitorPos(GLFWmonitor IN monitor, int OPTIONAL OUT x, int OPTIONAL OUT y)
        glfwGetMonitorPos, &
        ! -- void glfwGetMonitorWorkarea(GLFWmonitor IN monitor, int OPTIONAL OUT x, int OPTIONAL OUT y,
        !                                int OPTIONAL OUT w, int OPTIONAL OUT h)
        glfwGetMonitorWorkarea, &
        ! -- void glfwGetMonitorPhysicalSize(GLFWmonitor IN monitor, int OPTIONAL OUT widthMM,
        !                                    int OPTIONAL OUT heightMM)
        glfwGetMonitorPhysicalSize, &
        ! -- void glfwGetMonitorContentScale(GLFWmonitor IN monitor, float OPTIONAL OUT xscale,
        !                                    float OPTIONAL OUT yscale)
        glfwGetMonitorContentScale, &
        ! -- char POINTER glfwGetMonitorName(GLFWmonitor IN monitor) result(name)
        glfwGetMonitorName, &
        ! -- void glfwSetMonitorUserPointer(GLFWmonitor IN monitor, type(c_ptr) IN user_pointer)
        glfwSetMonitorUserPointer, &
        ! -- type(c_ptr) glfwGetMonitorUserPointer(GLFWmonitor IN monitor) result(user_pointer)
        glfwGetMonitorUserPointer, &
        ! -- void glfwSetMonitorCallback(GLFWmonitorfun OPTIONAL IN callback,
        !                                GLFWmonitorfun POINTER OPTIONAL OUT prev_callback)
        glfwSetMonitorCallback, &
        ! -- GLFWvidmode(:) POINTER glfwGetVideoModes(GLFWmonitor IN monitor) result(vidmodes)
        glfwGetVideoModes, &
        ! -- GLFWvidmode POINTER glfwGetVideoMode(GLFWmonitor IN monitor) result(vidmode)
        glfwGetVideoMode, &
        ! -- void glfwSetGamma(GLFWmonitor IN monitor, real IN gamma)
        glfwSetGamma, &
        ! -- GLFWgammaramp glfwGetGammaRamp(GLFWmonitor IN monitor) result(gammaramp)
        glfwGetGammaRamp, &
        ! -- void glfwSetGammaRamp(GLFWmonitor IN monitor, GLFWgammaramp IN gammaramp)
        glfwSetGammaRamp, &
        ! -- void glfwDefaultWindowHints(void)
        glfwDefaultWindowHints, &
        ! -- void glfwWindowHint(int IN hint, int IN value)
        glfwWindowHint, &
        ! -- void glfwWindowHintString(int IN hint, char IN value)
        glfwWindowHintString, &
        ! -- GLFWwindow glfwCreateWindow(int IN width, int IN height, char IN title,
        !                                GLFWmonitor OPTIONAL IN monitor, GLFWwindow OPTIONAL IN share) result(window)
        glfwCreateWindow, &
        ! -- void glfwDestroyWindow(GLFWwindow IN window)
        glfwDestroyWindow, &
        ! -- logical glfwWindowShouldClose(GLFWwindow IN window) result(closeflag)
        glfwWindowShouldClose, &
        ! -- void glfwSetWindowShouldClose(GLFWwindow IN window, logical IN val)
        glfwSetWindowShouldClose, &
        ! -- char POINTER glfwGetWindowTitle(GLFWwindow IN window) result(title)
        glfwGetWindowTitle, &
        ! -- void glfwSetWindowTitle(GLFWwindow IN window, char IN title)
        glfwSetWindowTitle, &
        ! -- void glfwSetWindowIcon(GLFWwindow IN window, GLFWimage(:) OPTIONAL IN images)
        glfwSetWindowIcon, &
        ! -- void glfwGetWindowPos(GLFWwindow IN window, int OPTIONAL OUT x, int OPTIONAL OUT y)
        glfwGetWindowPos, &
        ! -- void glfwSetWindowPos(GLFWwindow IN window, int IN x, int IN y)
        glfwSetWindowPos, &
        ! -- void glfwGetWindowSize(GLFWwindow IN window, int OPTIONAL OUT width, int OPTIONAL OUT height)
        glfwGetWindowSize, &
        ! -- void glfwSetWindowSizeLimits(GLFWwindow IN window, int IN minwidth, int IN minheight,
        !                                 int IN maxwidth, int IN maxheight)
        glfwSetWindowSizeLimits, &
        ! -- void glfwSetWindowAspectRatio(GLFWwindow IN window, int IN numer, int IN denom)
        glfwSetWindowAspectRatio, &
        ! -- void glfwSetWindowSize(GLFWwindow IN window, int IN width, int IN height)
        glfwSetWindowSize, &
        ! -- void glfwGetFramebufferSize(GLFWwindow IN window, int OPTIONAL OUT width, int OPTIONAL OUT height)
        glfwGetFramebufferSize, &
        ! -- void glfwGetWindowFrameSize(GLFWwindow IN window, int OPTIONAL OUT left, int OPTIONAL OUT top,
        !                                int OPTIONAL OUT right, int OPTIONAL OUT bottom)
        glfwGetWindowFrameSize, &
        ! -- void glfwGetWindowContentScale(GLFWwindow IN window, float OPTIONAL OUT xscale, float OPTIONAL OUT yscale)
        glfwGetWindowContentScale, &
        ! -- float glfwGetWindowOpacity(GLFWwindow IN window) result(opacity)
        glfwGetWindowOpacity, &
        ! -- void glfwSetWindowOpacity(GLFWwindow IN window, float IN opacity)
        glfwSetWindowOpacity, &
        ! -- void glfwIconifyWindow(GLFWwindow IN window)
        glfwIconifyWindow, &
        ! -- void glfwRestoreWindow(GLFWwindow IN window)
        glfwRestoreWindow, &
        ! -- void glfwMaximizeWindow(GLFWwindow IN window)
        glfwMaximizeWindow, &
        ! -- void glfwShowWindow(GLFWwindow IN window)
        glfwShowWindow, &
        ! -- void glfwHideWindow(GLFWwindow IN window)
        glfwHideWindow, &
        ! -- void glfwFocusWindow(GLFWwindow IN window)
        glfwFocusWindow, &
        ! -- void glfwRequestWindowAttention(GLFWwindow IN window)
        glfwRequestWindowAttention, &
        ! -- GLFWmonitor glfwGetWindowMonitor(GLFWwindow IN window) result(monitor)
        glfwGetWindowMonitor, &
        ! -- void glfwSetWindowMonitor(GLFWwindow IN window, GLFWmonitor OPTIONAL IN monitor,
        !                              int IN x, int IN y, int IN width, int IN height, int IN refresh_rate)
        glfwSetWindowMonitor, &
        ! -- int glfwGetWindowAttrib(GLFWwindow IN window, int IN attrib) result(val)
        glfwGetWindowAttrib, &
        ! -- void glfwSetWindowAttrib(GLFWwindow IN window, int IN attrib, int IN val)
        glfwSetWindowAttrib, &
        ! -- void glfwSetWindowUserPointer(GLFWwindow IN window, void* IN user_pointer)
        glfwSetWindowUserPointer, &
        ! -- void* glfwGetWindowUserPointer(GLFWwindow IN window) result(user_pointer)
        glfwGetWindowUserPointer, &
        ! -- GLFWwindow* glf90wGetWindowHandle(GLFWwindow IN window) result(handle)
        glf90wGetWindowHandle, &
        ! -- void glfwSetWindowPosCallback(GLFWwindow IN window, GLFWwindowposfun OPTIONAL IN callback,
        !                                  GLFWwindowposfun POINTER OPTIONAL OUT prev_callback)
        glfwSetWindowPosCallback, &
        ! -- void glfwSetWindowSizeCallback(GLFWwindow IN window, GLFWwindowsizefun OPTIONAL IN callback,
        !                                   GLFWwindowsizefun POINTER OPTIONAL OUT prev_callback)
        glfwSetWindowSizeCallback, &
        ! -- void glfwSetWindowCloseCallback(GLFWwindow IN window, GLFWwindowclosefun OPTIONAL IN callback,
        !                                    GLFWwindowclosefun POINTER OPTIONAL OUT prev_callback)
        glfwSetWindowCloseCallback, &
        ! -- void glfwSetWindowRefreshCallback(GLFWwindow IN window, GLFWwindowrefreshfun OPTIONAL IN callback,
        !                                      GLFWwindowrefreshfun POINTER OPTIONAL OUT prev_callback)
        glfwSetWindowRefreshCallback, &
        ! -- void glfwSetWindowFocusCallback(GLFWwindow IN window, GLFWwindowfocusfun OPTIONAL IN callback,
        !                                    GLFWwindowfocusfun POINTER OPTIONAL OUT prev_callback)
        glfwSetWindowFocusCallback, &
        ! -- void glfwSetWindowIconifyCallback(GLFWwindow IN window, GLFWwindowiconifyfun OPTIONAL IN callback,
        !                                      GLFWwindowiconifyfun POINTER OPTIONAL OUT prev_callback)
        glfwSetWindowIconifyCallback, &
        ! -- void glfwSetWindowMaximizeCallback(GLFWwindow IN window, GLFWwindowmaximizefun OPTIONAL IN callback,
        !                                       GLFWwindowmaximizefun POINTER OPTIONAL OUT prev_callback)
        glfwSetWindowMaximizeCallback, &
        ! -- void glfwSetFramebufferSizeCallback(GLFWwindow IN window, GLFWframebuffersizefun OPTIONAL IN callback,
        !                                        GLFWframebuffersizefun POINTER OPTIONAL OUT prev_callback)
        glfwSetFramebufferSizeCallback, &
        ! -- void glfwSetWindowContentScaleCallback(GLFWwindow IN window, GLFWwindowcontentscalefun OPTIONAL IN callback,
        !                                           GLFWwindowcontentscalefun POINTER OPTIONAL OUT prev_callback)
        glfwSetWindowContentScaleCallback, &
        ! -- void glfwPollEvents()
        glfwPollEvents, &
        ! -- void glfwWaitEvents()
        glfwWaitEvents, &
        ! -- void glfwWaitEventsTimeout(double IN timeout)
        glfwWaitEventsTimeout, &
        ! -- void glfwPostEmptyEvent()
        glfwPostEmptyEvent, &
        ! -- int glfwGetInputMode(GLFWwindow IN window, int IN mode) result(val)
        glfwGetInputMode, &
        ! -- void glfwSetInputMode(GLFWwindow IN window, int IN mode, int IN val)
        glfwSetInputMode, &
        ! -- logical glfwRawMouseMotionSupported() result(supported)
        glfwRawMouseMotionSupported, &
        ! -- char POINTER glfwGetKeyName(int IN key, int IN scancode) result(name)
        glfwGetKeyName, &
        ! -- int glfwGetKeyScancode(int IN key) result(scancode)
        glfwGetKeyScancode, &
        ! -- int glfwGetKey(GLFWwindow IN window, int IN key) result(status)
        glfwGetKey, &
        ! -- int glfwGetMouseButton(GLFWwindow IN window, int IN button) result(status)
        glfwGetMouseButton, &
        ! -- void glfwGetCursorPos(GLFWwindow IN window, double OPTIONAL OUT x, double OPTIONAL OUT y)
        glfwGetCursorPos, &
        ! -- void glfwSetCursorPos(GLFWwindow IN window, double IN x, double IN y)
        glfwSetCursorPos, &
        ! -- GLFWcursor glfwCreateCursor(GLFWimage IN image, int IN xhot, int IN yhot) result(cursor)
        glfwCreateCursor, &
        ! -- GLFWcursor glfwCreateStandardCursor(int IN shape) result(cursor)
        glfwCreateStandardCursor, &
        ! -- void glfwDestroyCursor(GLFWcursor IN cursor)
        glfwDestroyCursor, &
        ! -- void glfwSetCursor(GLFWwindow IN window, GLFWcursor OPTIONAL IN cursor)
        glfwSetCursor, &
        ! -- void glfwSetKeyCallback(GLFWwindow IN window, GLFWkeyfun OPTIONAL IN callback,
        !                            GLFWkeyfun POINTER OPTIONAL OUT prev_callback)
        glfwSetKeyCallback, &
        ! -- void glfwSetCharCallback(GLFWwindow IN window, GLFWcharfun OPTIONAL IN callback,
        !                             GLFWcharfun POINTER OPTIONAL OUT prev_callback)
        glfwSetCharCallback, &
        ! -- void glfwSetCharModsCallback(GLFWwindow IN window, GLFWcharmodsfun OPTIONAL IN callback,
        !                                 GLFWcharmodsfun POINTER OPTIONAL OUT prev_callback)
        glfwSetCharModsCallback, &
        ! -- void glfwSetMouseButtonCallback(GLFWwindow IN window, GLFWmousebuttonfun OPTIONAL IN callback,
        !                                    GLFWmousebuttonfun POINTER OPTIONAL OUT prev_callback)
        glfwSetMouseButtonCallback, &
        ! -- void glfwSetCursorPosCallback(GLFWwindow IN window, GLFWcursorposfun OPTIONAL IN callback,
        !                                  GLFWcursorposfun POINTER OPTIONAL OUT prev_callback)
        glfwSetCursorPosCallback, &
        ! -- void glfwSetCursorEnterCallback(GLFWwindow IN window, GLFWcursorenterfun OPTIONAL IN callback,
        !                                    GLFWcursorenterfun POINTER OPTIONAL OUT prev_callback)
        glfwSetCursorEnterCallback, &
        ! -- void glfwSetScrollCallback(GLFWwindow IN window, GLFWscrollfun OPTIONAL IN callback,
        !                               GLFWscrollfun POINTER OPTIONAL OUT prev_callback)
        glfwSetScrollCallback, &
        ! -- void glfwSetDropCallback(GLFWwindow IN window, GLFWdropfun OPTIONAL IN callback,
        !                             GLFWdropfun POINTER OPTIONAL OUT prev_callback)
        glfwSetDropCallback, &
        ! -- logical glfwJoystickPresent(int IN jid) result(is_present)
        glfwJoystickPresent, &
        ! -- real(:) POINTER glfwGetJoystickAxes(int IN jid) result(axes)
        ! NOTE: The "count" parameter from the original function can be obtained from size(axes) instead
        !       size(axes) = 0 if joystick is not present (axes == NULL from C side)
        glfwGetJoystickAxes, &
        ! -- int8(:) POINTER glfwGetJoystickButtons(int IN jid) result(states)
        glfwGetJoystickButtons, &
        ! -- int8(:) POINTER glfwGetJoystickHats(int IN jid) result(states)
        glfwGetJoystickHats, &
        ! -- char POINTER glfwGetJoystickName(int IN jid) result(name)
        glfwGetJoystickName, &
        ! -- char POINTER glfwGetJoystickGUID(int IN jid) result(GUID)
        glfwGetJoystickGUID, &
        ! -- void glfwSetJoystickUserPointer(int IN jid, void* IN user_pointer)
        glfwSetJoystickUserPointer, &
        ! -- void* glfwGetJoystickUserPointer(int IN jid) result(user_pointer)
        glfwGetJoystickUserPointer, &
        ! -- logical glfwJoystickIsGamepad(int IN jid) result(is_gamepad)
        glfwJoystickIsGamepad, &
        ! -- void glfwSetJoystickCallback(GLFWjoystickfun OPTIONAL IN callback,
        !                                 GLFWjoystickfun POINTER OPTIONAL OUT prev_callback)
        glfwSetJoystickCallback, &
        ! -- void glfwUpdateGamepadMappings(char IN mappings, int OPTIONAL OUT ierr)
        glfwUpdateGamepadMappings, &
        ! -- char POINTER glfwGetGamepadName(int IN jid) result(name)
        glfwGetGamepadName, &
        ! -- void glfwGetGamepadState(int IN jid, GLFWgamepadstate OUT state, int OPTIONAL OUT ierr)
        glfwGetGamepadState, &
        ! -- void glfwSetClipboardString(GLFWwindow OPTIONAL IN window, char IN string)
        glfwSetClipboardString, &
        ! -- char POINTER glfwGetClipboardString(GLFWwindow OPTIONAL IN window) result(string)
        glfwGetClipboardString, &
        ! -- double glfwGetTime() result(time)
        glfwGetTime, &
        ! -- void glfwSetTime(double IN time)
        glfwSetTime, &
        ! -- long glfwGetTimerValue() result(value)
        glfwGetTimerValue, &
        ! -- long glfwGetTimerFrequency() result(frequency)
        glfwGetTimerFrequency, &
        ! -- void glfwMakeContextCurrent(GLFWwindow OPTIONAL IN window)
        glfwMakeContextCurrent, &
        ! -- GLFWwindow glfwGetCurrentContext() result(window)
        glfwGetCurrentContext, &
        ! -- void glfwSwapBuffers(GLFWwindow IN window)
        glfwSwapBuffers, &
        ! -- void glfwSwapInterval(int IN interval)
        glfwSwapInterval, &
        ! -- logical glfwExtensionSupported(char IN extension) result(supported)
        glfwExtensionSupported, &
        ! -- GLFWglproc glfwGetProcAddress(char IN procname) result(procaddr)
        glfwGetProcAddress, &
        ! -- logical glfwVulkanSupported() result(supported)
        glfwVulkanSupported, &
        ! -- GLFWvkproc glfwGetInstanceProcAddress(VkInstance IN instance, char IN procname) result(procaddr)
        glfwGetInstanceProcAddress, &
        ! -- logical glfwGetPhysicalDevicePresentationSupport(VkInstance IN instance, VkPhysicalDevice IN device,
        !                                                     int32 IN queuefamily) result(supported)
        glfwGetPhysicalDevicePresentationSupport, &
        ! -- int glfwCreateWindowSurface(VkInstance IN instance, GLFWwindow IN window,
        !                                VkAllocationCallbacks* OPTIONAL IN allocator, int64 OUT surface) result(res)
        glfwCreateWindowSurface, &
        ! -- character(:), dimension(:) glfwGetRequiredInstanceExtensions(void) result(names)
        glfwGetRequiredInstanceExtensions


    ! --------------------------------------------------------------------------
    ! GLF90W C function interfaces
    ! --------------------------------------------------------------------------


    interface
        function c_glfwInit() result(success) bind(C, name="glfwInit")
            import
            implicit none
            integer(kind=c_int) :: success
        end function c_glfwInit

        subroutine c_glfwTerminate() bind(C, name="glfwTerminate")
        end subroutine c_glfwTerminate

        subroutine glfwInitHint(hint, value) bind(C, name="glfwInitHint")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: hint
            integer(kind=c_int), value, intent(in) :: value
        end subroutine glfwInitHint

        subroutine c_glfwInitAllocator(allocator) bind(C, name="glfwInitAllocator")
            import
            implicit none
            type(c_GLFWallocator), optional, intent(in) :: allocator
        end subroutine c_glfwInitAllocator

        subroutine glfwInitVulkanLoader(loader) bind(C, name="glfwInitVulkanLoader")
            import
            implicit none
            type(c_funptr), value, intent(in) :: loader
        end subroutine glfwInitVulkanLoader

        subroutine glfwGetVersion(major, minor, rev) bind(C, name="glfwGetVersion")
            import
            implicit none
            integer(kind=c_int), optional, intent(out) :: major
            integer(kind=c_int), optional, intent(out) :: minor
            integer(kind=c_int), optional, intent(out) :: rev
        end subroutine glfwGetVersion

        function c_glfwGetVersionString() result(str) bind(C, name="glfwGetVersionString")
            import
            implicit none
            type(c_ptr) :: str
        end function c_glfwGetVersionString

        function c_glfwGetError(description) result(error_code) bind(C, name="glfwGetError")
            import
            implicit none
            type(c_ptr), optional :: description
            integer(kind=c_int)   :: error_code
        end function c_glfwGetError

        function c_glfwSetErrorCallback(callback) result(prev_callback) bind(C, name="glfwSetErrorCallback")
            import
            implicit none
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetErrorCallback

        function glfwGetPlatform() result(platform) bind(C, name="glfwGetPlatform")
            import
            implicit none
            integer(kind=c_int) :: platform
        end function glfwGetPlatform

        function c_glfwPlatformSupported(platform) result(supported) bind(C, name="glfwPlatformSupported")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: platform
            integer(kind=c_int)                    :: supported
        end function c_glfwPlatformSupported

        function c_glfwGetMonitors(count) result(monitors) bind(C, name="glfwGetMonitors")
            import
            implicit none
            integer(kind=c_int) :: count
            type(c_ptr)         :: monitors
        end function c_glfwGetMonitors

        function c_glfwGetPrimaryMonitor() result(monitor) bind(C, name="glfwGetPrimaryMonitor")
            import
            implicit none
            type(c_ptr) :: monitor
        end function c_glfwGetPrimaryMonitor

        subroutine c_glfwGetMonitorPos(monitor, x, y) bind(C, name="glfwGetMonitorPos")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: monitor
            integer(kind=c_int), optional, intent(out) :: x, y
        end subroutine c_glfwGetMonitorPos

        subroutine c_glfwGetMonitorWorkarea(monitor, x, y, w, h) bind(C, name="glfwGetMonitorWorkarea")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: monitor
            integer(kind=c_int), optional, intent(out) :: x, y, w, h
        end subroutine c_glfwGetMonitorWorkarea

        subroutine c_glfwGetMonitorPhysicalSize(monitor, widthMM, heightMM) bind(C, name="glfwGetMonitorPhysicalSize")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: monitor
            integer(kind=c_int), optional, intent(out) :: widthMM, heightMM
        end subroutine c_glfwGetMonitorPhysicalSize

        subroutine c_glfwGetMonitorContentScale(monitor, xscale, yscale) bind(C, name="glfwGetMonitorContentScale")
            import
            implicit none
            type(c_ptr), value,           intent(in)  :: monitor
            real(kind=c_float), optional, intent(out) :: xscale, yscale
        end subroutine c_glfwGetMonitorContentScale

        function c_glfwGetMonitorName(monitor) result(name) bind(C, name="glfwGetMonitorName")
            import
            implicit none
            type(c_ptr), value, intent(in) :: monitor
            type(c_ptr)                    :: name
        end function c_glfwGetMonitorName

        subroutine c_glfwSetMonitorUserPointer(monitor, ptr) bind(C, name="glfwSetMonitorUserPointer")
            import
            implicit none
            type(c_ptr), value, intent(in) :: monitor
            type(c_ptr), value, intent(in) :: ptr
        end subroutine c_glfwSetMonitorUserPointer

        function c_glfwGetMonitorUserPointer(monitor) result(ptr) bind(C, name="glfwGetMonitorUserPointer")
            import
            implicit none
            type(c_ptr), value, intent(in) :: monitor
            type(c_ptr)                    :: ptr
        end function c_glfwGetMonitorUserPointer

        function c_glfwSetMonitorCallback(callback) result(prev_callback) bind(C, name="glfwSetMonitorCallback")
            import
            implicit none
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetMonitorCallback

        function c_glfwGetVideoModes(monitor, count) result(vidmodes) bind(C, name="glfwGetVideoModes")
            import
            implicit none
            type(c_ptr), value, intent(in) :: monitor
            integer(kind=c_int)            :: count
            type(c_ptr)                    :: vidmodes
        end function c_glfwGetVideoModes

        function c_glfwGetVideoMode(monitor) result(vidmode) bind(C, name="glfwGetVideoMode")
            import
            implicit none
            type(c_ptr), value, intent(in) :: monitor
            type(c_ptr)                    :: vidmode
        end function c_glfwGetVideoMode

        subroutine c_glfwSetGamma(monitor, gamma) bind(C, name="glfwSetGamma")
            import
            implicit none
            type(c_ptr),        value, intent(in) :: monitor
            real(kind=c_float), value, intent(in) :: gamma
        end subroutine c_glfwSetGamma

        function c_glfwGetGammaRamp(monitor) result(gammaramp) bind(C, name="glfwGetGammaRamp")
            import
            type(c_ptr), value, intent(in) :: monitor
            type(c_ptr)                    :: gammaramp
        end function c_glfwGetGammaRamp

        subroutine c_glfwSetGammaRamp(monitor, gammaramp) bind(C, name="glfwSetGammaRamp")
            import
            type(c_ptr), value, intent(in) :: monitor
            type(c_ptr), value, intent(in) :: gammaramp
        end subroutine c_glfwSetGammaRamp

        subroutine glfwDefaultWindowHints() bind(C, name="glfwDefaultWindowHints")
        end subroutine glfwDefaultWindowHints

        subroutine glfwWindowHint(hint, value) bind(C, name="glfwWindowHint")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: hint
            integer(kind=c_int), value, intent(in) :: value
        end subroutine glfwWindowHint

        subroutine c_glfwWindowHintString(hint, val) bind(C, name="glfwWindowHintString")
            import
            implicit none
            integer(kind=c_int), value,                  intent(in) :: hint
            character(len=1, kind=c_char), dimension(*), intent(in) :: val
        end subroutine c_glfwWindowHintString

        function c_glfwCreateWindow(width, height, title, monitor, share) result(window) bind(C, name="glfwCreateWindow")
            import
            implicit none
            integer(kind=c_int), value,                  intent(in) :: width, height
            character(len=1, kind=c_char), dimension(*), intent(in) :: title
            type(c_ptr), value,                          intent(in) :: monitor
            type(c_ptr), value,                          intent(in) :: share
            type(c_ptr)                                             :: window
        end function c_glfwCreateWindow

        subroutine c_glfwDestroyWindow(window) bind(C, name="glfwDestroyWindow")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwDestroyWindow

        function c_glfwWindowShouldClose(window) result(closeflag) bind(C, name="glfwWindowShouldClose")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
            integer(kind=c_int)            :: closeflag
        end function c_glfwWindowShouldClose

        subroutine c_glfwSetWindowShouldClose(window, val) bind(C, name="glfwSetWindowShouldClose")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: val
        end subroutine c_glfwSetWindowShouldClose

        function c_glfwGetWindowTitle(window) result(title) bind(C, name="glfwGetWindowTitle")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
            type(c_ptr)                    :: title
        end function c_glfwGetWindowTitle

        subroutine c_glfwSetWindowTitle(window, title) bind(C, name="glfwSetWindowTitle")
            import
            implicit none
            type(c_ptr), value,                          intent(in) :: window
            character(len=1, kind=c_char), dimension(*), intent(in) :: title
        end subroutine c_glfwSetWindowTitle

        subroutine c_glfwSetWindowIcon(window, count, images) bind(C, name="glfwSetWindowIcon")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: count
            ! const GLFWimage*, may be NULL when count is 0
            type(c_ptr),         value, intent(in) :: images
        end subroutine c_glfwSetWindowIcon

        subroutine c_glfwGetWindowPos(window, x, y) bind(C, name="glfwGetWindowPos")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: window
            integer(kind=c_int), optional, intent(out) :: x, y
        end subroutine c_glfwGetWindowPos

        subroutine c_glfwSetWindowPos(window, x, y) bind(C, name="glfwSetWindowPos")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: x, y
        end subroutine c_glfwSetWindowPos

        subroutine c_glfwGetWindowSize(window, width, height) bind(C, name="glfwGetWindowSize")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: window
            integer(kind=c_int), optional, intent(out) :: width, height
        end subroutine c_glfwGetWindowSize

        subroutine c_glfwSetWindowSizeLimits(window, minw, minh, maxw, maxh) bind(C, name="glfwSetWindowSizeLimits")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: minw, minh, maxw, maxh
        end subroutine c_glfwSetWindowSizeLimits

        subroutine c_glfwSetWindowAspectRatio(window, numer, denom) bind(C, name="glfwSetWindowAspectRatio")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: numer, denom
        end subroutine c_glfwSetWindowAspectRatio

        subroutine c_glfwSetWindowSize(window, width, height) bind(C, name="glfwSetWindowSize")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: width, height
        end subroutine c_glfwSetWindowSize

        subroutine c_glfwGetFramebufferSize(window, width, height) bind(C, name="glfwGetFramebufferSize")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: window
            integer(kind=c_int), optional, intent(out) :: width, height
        end subroutine c_glfwGetFramebufferSize

        subroutine c_glfwGetWindowFrameSize(window, left, top, right, bottom) bind(C, name="glfwGetWindowFrameSize")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: window
            integer(kind=c_int), optional, intent(out) :: left, top, right, bottom
        end subroutine c_glfwGetWindowFrameSize

        subroutine c_glfwGetWindowContentScale(window, xscale, yscale) bind(C, name="glfwGetWindowContentScale")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: window
            real(kind=c_float),  optional, intent(out) :: xscale, yscale
        end subroutine c_glfwGetWindowContentScale

        function c_glfwGetWindowOpacity(window) result(opacity) bind(C, name="glfwGetWindowOpacity")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
            real(kind=c_float)             :: opacity
        end function c_glfwGetWindowOpacity

        subroutine c_glfwSetWindowOpacity(window, opacity) bind(C, name="glfwSetWindowOpacity")
            import
            implicit none
            type(c_ptr),        value, intent(in) :: window
            real(kind=c_float), value, intent(in) :: opacity
        end subroutine c_glfwSetWindowOpacity

        subroutine c_glfwIconifyWindow(window) bind(C, name="glfwIconifyWindow")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwIconifyWindow

        subroutine c_glfwRestoreWindow(window) bind(C, name="glfwRestoreWindow")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwRestoreWindow

        subroutine c_glfwMaximizeWindow(window) bind(C, name="glfwMaximizeWindow")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwMaximizeWindow

        subroutine c_glfwShowWindow(window) bind(C, name="glfwShowWindow")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwShowWindow

        subroutine c_glfwHideWindow(window) bind(C, name="glfwHideWindow")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwHideWindow

        subroutine c_glfwFocusWindow(window) bind(C, name="glfwFocusWindow")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwFocusWindow

        subroutine c_glfwRequestWindowAttention(window) bind(C, name="glfwRequestWindowAttention")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwRequestWindowAttention

        function c_glfwGetWindowMonitor(window) result(monitor) bind(C, name="glfwGetWindowMonitor")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
            type(c_ptr)                    :: monitor
        end function c_glfwGetWindowMonitor

        subroutine c_glfwSetWindowMonitor(window, monitor, x, y, w, h, refresh_rate) bind(C, name="glfwSetWindowMonitor")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            type(c_ptr),         value, intent(in) :: monitor
            integer(kind=c_int), value, intent(in) :: x, y, w, h, refresh_rate
        end subroutine c_glfwSetWindowMonitor

        function c_glfwGetWindowAttrib(window, attrib) result(val) bind(C, name="glfwGetWindowAttrib")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: attrib
            integer(kind=c_int)                    :: val
        end function c_glfwGetWindowAttrib

        subroutine c_glfwSetWindowAttrib(window, attrib, val) bind(C, name="glfwSetWindowAttrib")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: attrib
            integer(kind=c_int), value, intent(in) :: val
        end subroutine c_glfwSetWindowAttrib

        subroutine c_glfwSetWindowUserPointer(window, user_pointer) bind(C, name="glfwSetWindowUserPointer")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
            type(c_ptr), value, intent(in) :: user_pointer
        end subroutine c_glfwSetWindowUserPointer

        function c_glfwGetWindowUserPointer(window) result(user_pointer) bind(C, name="glfwGetWindowUserPointer")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
            type(c_ptr)                    :: user_pointer
        end function c_glfwGetWindowUserPointer

        function c_glfwSetWindowPosCallback(window, callback) result(prev_callback) bind(C, name="glfwSetWindowPosCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetWindowPosCallback

        function c_glfwSetWindowSizeCallback(window, callback) result(prev_callback) bind(C, name="glfwSetWindowSizeCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetWindowSizeCallback

        function c_glfwSetWindowCloseCallback(window, callback) result(prev_callback) bind(C, name="glfwSetWindowCloseCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetWindowCloseCallback

        function c_glfwSetWindowRefreshCallback(window, callback) &
        result(prev_callback) bind(C, name="glfwSetWindowRefreshCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetWindowRefreshCallback

        function c_glfwSetWindowFocusCallback(window, callback) result(prev_callback) bind(C, name="glfwSetWindowFocusCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetWindowFocusCallback

        function c_glfwSetWindowIconifyCallback(window, callback) &
        result(prev_callback) bind(C, name="glfwSetWindowIconifyCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetWindowIconifyCallback

        function c_glfwSetWindowMaximizeCallback(window, callback) &
        result(prev_callback) bind(C, name="glfwSetWindowMaximizeCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetWindowMaximizeCallback

        function c_glfwSetFramebufferSizeCallback(window, callback) &
        result(prev_callback) bind(C, name="glfwSetFramebufferSizeCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetFramebufferSizeCallback

        function c_glfwSetWindowContentScaleCallback(window, callback) &
        result(prev_callback) bind(C, name="glfwSetWindowContentScaleCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetWindowContentScaleCallback

        subroutine glfwPollEvents() bind(C, name="glfwPollEvents")
        end subroutine glfwPollEvents

        subroutine glfwWaitEvents() bind(C, name="glfwWaitEvents")
        end subroutine glfwWaitEvents

        subroutine glfwWaitEventsTimeout(timeout) bind(C, name="glfwWaitEventsTimeout")
            import
            implicit none
            real(kind=c_double), value, intent(in) :: timeout
        end subroutine glfwWaitEventsTimeout

        subroutine glfwPostEmptyEvent() bind(C, name="glfwPostEmptyEvent")
        end subroutine glfwPostEmptyEvent

        function c_glfwGetInputMode(window, mode) result(val) bind(C, name="glfwGetInputMode")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: mode
            integer(kind=c_int)                    :: val
        end function c_glfwGetInputMode

        subroutine c_glfwSetInputMode(window, mode, val) bind(C, name="glfwSetInputMode")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: mode
            integer(kind=c_int), value, intent(in) :: val
        end subroutine c_glfwSetInputMode

        function c_glfwRawMouseMotionSupported() result(supported) bind(C, name="glfwRawMouseMotionSupported")
            import
            implicit none
            integer(kind=c_int) :: supported
        end function c_glfwRawMouseMotionSupported

        function c_glfwGetKeyName(key, scancode) result(name) bind(C, name="glfwGetKeyName")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: key
            integer(kind=c_int), value, intent(in) :: scancode
            type(c_ptr)                            :: name
        end function c_glfwGetKeyName

        function glfwGetKeyScancode(key) result(scancode) bind(C, name="glfwGetKeyScancode")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: key
            integer(kind=c_int)                    :: scancode
        end function glfwGetKeyScancode

        function c_glfwGetKey(window, key) result(status) bind(C, name="glfwGetKey")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: key
            integer(kind=c_int)                    :: status
        end function c_glfwGetKey

        function c_glfwGetMouseButton(window, button) result(status) bind(C, name="glfwGetMouseButton")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            integer(kind=c_int), value, intent(in) :: button
            integer(kind=c_int)                    :: status
        end function c_glfwGetMouseButton

        subroutine c_glfwGetCursorPos(window, x, y) bind(C, name="glfwGetCursorPos")
            import
            implicit none
            type(c_ptr), value,            intent(in)  :: window
            real(kind=c_double), optional, intent(out) :: x, y
        end subroutine c_glfwGetCursorPos

        subroutine c_glfwSetCursorPos(window, x, y) bind(C, name="glfwSetCursorPos")
            import
            implicit none
            type(c_ptr),         value, intent(in) :: window
            real(kind=c_double), value, intent(in) :: x, y
        end subroutine c_glfwSetCursorPos

        function c_glfwCreateCursor(image, xhot, yhot) result(cursor) bind(C, name="glfwCreateCursor")
            import
            implicit none
            type(c_GLFWimage),          intent(in) :: image
            integer(kind=c_int), value, intent(in) :: xhot, yhot
            type(c_ptr)                            :: cursor
        end function c_glfwCreateCursor

        function c_glfwCreateStandardCursor(cursor_shape) result(cursor) bind(C, name="glfwCreateStandardCursor")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: cursor_shape
            type(c_ptr)                            :: cursor
        end function c_glfwCreateStandardCursor

        subroutine c_glfwDestroyCursor(cursor) bind(C, name="glfwDestroyCursor")
            import
            implicit none
            type(c_ptr), value, intent(in) :: cursor
        end subroutine c_glfwDestroyCursor

        subroutine c_glfwSetCursor(window, cursor) bind(C, name="glfwSetCursor")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
            type(c_ptr), value, intent(in) :: cursor
        end subroutine c_glfwSetCursor

        function c_glfwSetKeyCallback(window, callback) result(prev_callback) bind(C, name="glfwSetKeyCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetKeyCallback

        function c_glfwSetCharCallback(window, callback) result(prev_callback) bind(C, name="glfwSetCharCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetCharCallback

        function c_glfwSetCharModsCallback(window, callback) result(prev_callback) bind(C, name="glfwSetCharModsCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetCharModsCallback

        function c_glfwSetMouseButtonCallback(window, callback) result(prev_callback) bind(C, name="glfwSetMouseButtonCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetMouseButtonCallback

        function c_glfwSetCursorPosCallback(window, callback) result(prev_callback) bind(C, name="glfwSetCursorPosCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetCursorPosCallback

        function c_glfwSetCursorEnterCallback(window, callback) result(prev_callback) bind(C, name="glfwSetCursorEnterCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetCursorEnterCallback

        function c_glfwSetScrollCallback(window, callback) result(prev_callback) bind(C, name="glfwSetScrollCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetScrollCallback

        function c_glfwSetDropCallback(window, callback) result(prev_callback) bind(C, name="glfwSetDropCallback")
            import
            implicit none
            type(c_ptr),    value, intent(in) :: window
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetDropCallback

        function c_glfwJoystickPresent(jid) result(jpresent) bind(C, name="glfwJoystickPresent")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            integer(kind=c_int)                    :: jpresent
        end function c_glfwJoystickPresent

        function c_glfwGetJoystickAxes(jid, count) result(axes) bind(C, name="glfwGetJoystickAxes")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            integer(kind=c_int)                    :: count
            type(c_ptr)                            :: axes
        end function c_glfwGetJoystickAxes

        function c_glfwGetJoystickButtons(jid, count) result(states) bind(C, name="glfwGetJoystickButtons")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            integer(kind=c_int)                    :: count
            type(c_ptr)                            :: states
        end function c_glfwGetJoystickButtons

        function c_glfwGetJoystickHats(jid, count) result(states) bind(C, name="glfwGetJoystickHats")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            integer(kind=c_int)                    :: count
            type(c_ptr)                            :: states
        end function c_glfwGetJoystickHats

        function c_glfwGetJoystickName(jid) result(name) bind(C, name="glfwGetJoystickName")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            type(c_ptr)                            :: name
        end function c_glfwGetJoystickName

        function c_glfwGetJoystickGUID(jid) result(GUID) bind(C, name="glfwGetJoystickGUID")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            type(c_ptr)                            :: GUID
        end function c_glfwGetJoystickGUID

        subroutine glfwSetJoystickUserPointer(jid, user_pointer) bind(C, name="glfwSetJoystickUserPointer")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            type(c_ptr),         value, intent(in) :: user_pointer
        end subroutine glfwSetJoystickUserPointer

        function glfwGetJoystickUserPointer(jid) result(user_pointer) bind(C, name="glfwGetJoystickUserPointer")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            type(c_ptr)                            :: user_pointer
        end function glfwGetJoystickUserPointer

        function c_glfwJoystickIsGamepad(jid) result(is_gamepad) bind(C, name="glfwJoystickIsGamepad")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            integer(kind=c_int)                    :: is_gamepad
        end function c_glfwJoystickIsGamepad

        function c_glfwSetJoystickCallback(callback) result(prev_callback) bind(C, name="glfwSetJoystickCallback")
            import
            implicit none
            type(c_funptr), value, intent(in) :: callback
            type(c_funptr)                    :: prev_callback
        end function c_glfwSetJoystickCallback

        function c_glfwUpdateGamepadMappings(mappings) result(success) bind(C, name="glfwUpdateGamepadMappings")
            import
            implicit none
            character(len=1, kind=c_char), dimension(*), intent(in) :: mappings
            integer(kind=c_int)                                     :: success
        end function c_glfwUpdateGamepadMappings

        function c_glfwGetGamepadName(jid) result(name) bind(C, name="glfwGetGamepadName")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            type(c_ptr)                            :: name
        end function c_glfwGetGamepadName

        function c_glfwGetGamepadState(jid, state) result(success) bind(C, name="glfwGetGamepadState")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            type(GLFWgamepadstate)                 :: state
            integer(kind=c_int)                    :: success
        end function c_glfwGetGamepadState

        subroutine c_glfwSetClipboardString(window, string) bind(C, name="glfwSetClipboardString")
            import
            implicit none
            type(c_ptr), value,                          intent(in) :: window
            character(len=1, kind=c_char), dimension(*), intent(in) :: string
        end subroutine c_glfwSetClipboardString

        function c_glfwGetClipboardString(window) result(string) bind(C, name="glfwGetClipboardString")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
            type(c_ptr)                    :: string
        end function c_glfwGetClipboardString

        function glfwGetTime() result(time) bind(C, name="glfwGetTime")
            import
            implicit none
            real(kind=c_double) :: time
        end function glfwGetTime

        subroutine glfwSetTime(time) bind(C, name="glfwSetTime")
            import
            implicit none
            real(kind=c_double), value, intent(in) :: time
        end subroutine glfwSetTime

        function glfwGetTimerValue() result(value) bind(C, name="glfwGetTimerValue")
            import
            implicit none
            integer(kind=c_int64_t) :: value
        end function glfwGetTimerValue

        function glfwGetTimerFrequency() result(frequency) bind(C, name="glfwGetTimerFrequency")
            import
            implicit none
            integer(kind=c_int64_t) :: frequency
        end function glfwGetTimerFrequency

        subroutine c_glfwMakeContextCurrent(window) bind(C, name="glfwMakeContextCurrent")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwMakeContextCurrent

        function c_glfwGetCurrentContext() result(window) bind(C, name="glfwGetCurrentContext")
            import
            implicit none
            type(c_ptr) :: window
        end function c_glfwGetCurrentContext

        subroutine c_glfwSwapBuffers(window) bind(C, name="glfwSwapBuffers")
            import
            implicit none
            type(c_ptr), value, intent(in) :: window
        end subroutine c_glfwSwapBuffers

        subroutine glfwSwapInterval(interval) bind(C, name="glfwSwapInterval")
            import
            implicit none
            integer(kind=c_int), value, intent(in) :: interval
        end subroutine glfwSwapInterval

        function c_glfwExtensionSupported(extension) result(supported) bind(C, name="glfwExtensionSupported")
            import
            implicit none
            character(len=1, kind=c_char), dimension(*), intent(in) :: extension
            integer(kind=c_int)                                     :: supported
        end function c_glfwExtensionSupported

        function c_glfwGetProcAddress(procname) result(procaddr) bind(C, name="glfwGetProcAddress")
            import
            implicit none
            character(len=1, kind=c_char), dimension(*), intent(in) :: procname
            type(c_funptr)                                          :: procaddr
        end function c_glfwGetProcAddress

        function c_glfwVulkanSupported() result(supported) bind(C, name="glfwVulkanSupported")
            import
            implicit none
            integer(kind=c_int) :: supported
        end function c_glfwVulkanSupported

        function c_glfwGetInstanceProcAddress(instance, procname) &
        result(procaddr) bind(C, name="glfwGetInstanceProcAddress")
            import
            implicit none
            type(c_ptr), value,                          intent(in) :: instance
            character(len=1, kind=c_char), dimension(*), intent(in) :: procname
            type(c_funptr)                                          :: procaddr
        end function c_glfwGetInstanceProcAddress

        function c_glfwGetPhysicalDevicePresentationSupport(instance, device, queuefamily) &
        result(supported) bind(C, name="glfwGetPhysicalDevicePresentationSupport")
            import
            implicit none
            type(c_ptr),             value, intent(in) :: instance
            type(c_ptr),             value, intent(in) :: device
            integer(kind=c_int32_t), value, intent(in) :: queuefamily
            integer(kind=c_int)                        :: supported
        end function c_glfwGetPhysicalDevicePresentationSupport

        function c_glfwCreateWindowSurface(instance, window, allocator, surface) &
        result(res) bind(C, name="glfwCreateWindowSurface")
            import
            implicit none
            type(c_ptr),             value, intent(in) :: instance
            type(c_ptr),             value, intent(in) :: window
            type(c_ptr),             value, intent(in) :: allocator
            integer(kind=c_int64_t),        intent(out) :: surface
            integer(kind=c_int)                        :: res
        end function c_glfwCreateWindowSurface

        function c_glfwGetRequiredInstanceExtensions(count) result(names) bind(C, name="glfwGetRequiredInstanceExtensions")
            import
            implicit none
            integer(kind=c_int32_t) :: count
            type(c_ptr)             :: names
        end function c_glfwGetRequiredInstanceExtensions
    end interface


    ! --------------------------------------------------------------------------
    ! GLF90W C-interoperability function interfaces
    ! --------------------------------------------------------------------------


    interface c_strlen
        pure function c_ptr_strlen(cstr) result(length) bind(C, name="strlen")
            import
            implicit none
            type(c_ptr), value, intent(in) :: cstr
            integer(kind=c_size_t)         :: length
        end function c_ptr_strlen

        pure function c_char_strlen(cstr) result(length) bind(C, name="strlen")
            import
            implicit none
            character(len=1, kind=c_char), dimension(*), intent(in) :: cstr
            integer(kind=c_size_t)                                  :: length
        end function c_char_strlen
    end interface c_strlen

    contains


        ! ----------------------------------------------------------------------
        ! GLF90W API procedures
        ! ----------------------------------------------------------------------


        recursive subroutine glfwInit(ierr)
            implicit none
            integer, optional, intent(out) :: ierr

            integer(kind=c_int) :: success

            success = c_glfwInit()
            if (present(ierr)) ierr = merge(1, 0, success == GLFW_FALSE)
        end subroutine glfwInit

        recursive subroutine glfwTerminate()
            implicit none
            type(GLF90Wwindow), pointer :: current, next

            call c_glfwTerminate()

            current => window_list_head
            do
                if (.not. associated(current)) exit

                next => current%next
                deallocate(current)
                current => next
            end do
            nullify(window_list_head)

            nullify(glf90wMonitorCallback)
            nullify(glf90wJoystickCallback)
        end subroutine glfwTerminate

        recursive subroutine glfwInitAllocator(allocator)
            implicit none
            type(GLFWallocator), optional, intent(in) :: allocator
            type(c_GLFWallocator) :: c_allocator

            procedure(GLFWallocatefun),   pointer :: allocate_fn
            procedure(GLFWreallocatefun), pointer :: reallocate_fn
            procedure(GLFWdeallocatefun), pointer :: deallocate_fn

            if (present(allocator)) then
                allocate_fn   => allocator%allocate_fn
                reallocate_fn => allocator%reallocate_fn
                deallocate_fn => allocator%deallocate_fn

                c_allocator%allocate_fn   = c_null_funptr
                c_allocator%reallocate_fn = c_null_funptr
                c_allocator%deallocate_fn = c_null_funptr
                if (associated(allocator%allocate_fn))   c_allocator%allocate_fn   = c_funloc(allocate_fn)
                if (associated(allocator%reallocate_fn)) c_allocator%reallocate_fn = c_funloc(reallocate_fn)
                if (associated(allocator%deallocate_fn)) c_allocator%deallocate_fn = c_funloc(deallocate_fn)
                c_allocator%user = allocator%user

                call c_glfwInitAllocator(c_allocator)
            else
                call c_glfwInitAllocator()
            end if
        end subroutine glfwInitAllocator

        recursive function glfwGetVersionString() result(string)
            implicit none
            character(len=:, kind=c_char), pointer :: string
            type(c_ptr) :: c_string

            c_string = c_glfwGetVersionString()
            call c_f_strpointer(c_string, string, c_strlen(c_string))
        end function glfwGetVersionString

        recursive function glfwGetError(description) result(error_code)
            implicit none
            character(len=:, kind=c_char), pointer, optional :: description
            integer(kind=c_int) :: error_code

            type(c_ptr) :: c_desc

            error_code = c_glfwGetError(c_desc)
            if (present(description)) then
                if (c_associated(c_desc)) then
                    call c_f_strpointer(c_desc, description, c_strlen(c_desc))
                else
                    nullify(description)
                end if
            end if
        end function glfwGetError

        recursive subroutine glfwSetErrorCallback(callback, prev_callback)
            implicit none
            procedure(GLFWerrorfun), optional :: callback
            procedure(GLFWerrorfun), pointer, optional, intent(out) :: prev_callback

            type(c_funptr) :: unused

            if (present(prev_callback)) prev_callback => glf90wErrorCallback
            if (present(callback)) then
                unused = c_glfwSetErrorCallback(c_funloc(glf90wErrorWrapper))
                glf90wErrorCallback => callback
            else
                unused = c_glfwSetErrorCallback(c_null_funptr)
                nullify(glf90wErrorCallback)
            end if
        end subroutine glfwSetErrorCallback

        recursive function glfwPlatformSupported(platform) result(supported)
            implicit none
            integer(kind=c_int), intent(in) :: platform
            logical                         :: supported

            supported = merge(.false., .true., c_glfwPlatformSupported(platform) == GLFW_FALSE)
        end function glfwPlatformSupported

        recursive function glfwGetMonitors() result(monitors)
            implicit none
            type(GLFWmonitor), dimension(:), allocatable :: monitors

            type(c_ptr) :: c_monitors
            integer(kind=c_int) :: count
            type(c_ptr), dimension(:), pointer :: c_array
            count = 0

            c_monitors = c_glfwGetMonitors(count)
            allocate(monitors(count))
            if (count > 0) then
                call c_f_pointer(c_monitors, c_array, [count])
                monitors(:)%handle = c_array
            end if
        end function glfwGetMonitors

        recursive function glfwGetPrimaryMonitor() result(monitor)
            implicit none
            type(GLFWmonitor) :: monitor

            monitor = GLFWmonitor(handle = c_glfwGetPrimaryMonitor())
        end function glfwGetPrimaryMonitor

        recursive subroutine glfwGetMonitorPos(monitor, x, y)
            implicit none
            type(GLFWmonitor),             intent(in)  :: monitor
            integer(kind=c_int), optional, intent(out) :: x, y

            call c_glfwGetMonitorPos(monitor%handle, x, y)
        end subroutine glfwGetMonitorPos

        recursive subroutine glfwGetMonitorWorkarea(monitor, x, y, width, height)
            implicit none
            type(GLFWmonitor),             intent(in)  :: monitor
            integer(kind=c_int), optional, intent(out) :: x, y, width, height

            call c_glfwGetMonitorWorkarea(monitor%handle, x, y, width, height)
        end subroutine glfwGetMonitorWorkarea

        recursive subroutine glfwGetMonitorPhysicalSize(monitor, widthMM, heightMM)
            implicit none
            type(GLFWmonitor),             intent(in)  :: monitor
            integer(kind=c_int), optional, intent(out) :: widthMM, heightMM

            call c_glfwGetMonitorPhysicalSize(monitor%handle, widthMM, heightMM)
        end subroutine glfwGetMonitorPhysicalSize

        recursive subroutine glfwGetMonitorContentScale(monitor, xscale, yscale)
            implicit none
            type(GLFWmonitor),            intent(in)  :: monitor
            real(kind=c_float), optional, intent(out) :: xscale, yscale

            call c_glfwGetMonitorContentScale(monitor%handle, xscale, yscale)
        end subroutine glfwGetMonitorContentScale

        recursive function glfwGetMonitorName(monitor) result(name)
            implicit none
            type(GLFWmonitor), intent(in) :: monitor
            character(len=:), pointer     :: name

            type(c_ptr) :: c_name

            c_name = c_glfwGetMonitorName(monitor%handle)
            if (c_associated(c_name)) then
                call c_f_strpointer(c_name, name, c_strlen(c_name))
            else
                nullify(name)
            end if
        end function glfwGetMonitorName

        recursive subroutine glfwSetMonitorUserPointer(monitor, user_pointer)
            implicit none
            type(GLFWmonitor), intent(in) :: monitor
            type(c_ptr),       intent(in) :: user_pointer

            call c_glfwSetMonitorUserPointer(monitor%handle, user_pointer)
        end subroutine glfwSetMonitorUserPointer

        recursive function glfwGetMonitorUserPointer(monitor) result(user_pointer)
            implicit none
            type(GLFWmonitor), intent(in) :: monitor
            type(c_ptr)                   :: user_pointer

            user_pointer = c_glfwGetMonitorUserPointer(monitor%handle)
        end function glfwGetMonitorUserPointer

        recursive subroutine glfwSetMonitorCallback(callback, prev_callback)
            implicit none
            procedure(GLFWmonitorfun), optional :: callback
            procedure(GLFWmonitorfun), pointer, optional, intent(out) :: prev_callback

            type(c_funptr) :: unused

            if (present(prev_callback)) prev_callback => glf90wMonitorCallback
            if (present(callback)) then
                unused = c_glfwSetMonitorCallback(c_funloc(glf90wMonitorWrapper))
                glf90wMonitorCallback => callback
            else
                unused = c_glfwSetMonitorCallback(c_null_funptr)
                nullify(glf90wMonitorCallback)
            end if
        end subroutine glfwSetMonitorCallback

        recursive function glfwGetVideoModes(monitor) result(vidmodes)
            implicit none
            type(GLFWmonitor), intent(in)            :: monitor
            type(GLFWvidmode), dimension(:), pointer :: vidmodes

            type(c_ptr) :: c_vidmodes
            integer(kind=c_int) :: count

            c_vidmodes = c_glfwGetVideoModes(monitor%handle, count)
            if (c_associated(c_vidmodes)) then
                call c_f_pointer(c_vidmodes, vidmodes, [count])
            else
                nullify(vidmodes)
            end if
        end function glfwGetVideoModes

        recursive function glfwGetVideoMode(monitor) result(vidmode)
            implicit none
            type(GLFWmonitor), intent(in) :: monitor
            type(GLFWvidmode), pointer    :: vidmode

            type(c_ptr) :: c_vidmode

            c_vidmode = c_glfwGetVideoMode(monitor%handle)
            if (c_associated(c_vidmode)) then
                call c_f_pointer(c_vidmode, vidmode)
            else
                nullify(vidmode)
            end if
        end function glfwGetVideoMode

        recursive subroutine glfwSetGamma(monitor, gamma_val)
            implicit none
            type(GLFWmonitor),  intent(in) :: monitor
            real(kind=c_float), intent(in) :: gamma_val

            call c_glfwSetGamma(monitor%handle, gamma_val)
        end subroutine glfwSetGamma

        recursive function glfwGetGammaRamp(monitor) result(gammaramp)
            implicit none
            type(GLFWmonitor), intent(in) :: monitor
            type(GLFWgammaramp)           :: gammaramp

            type(c_ptr)                                    :: c_ramp_ptr
            type(c_GLFWgammaramp),                 pointer :: c_ramp
            integer(kind=c_short), dimension(:),   pointer :: red, green, blue

            c_ramp_ptr = c_glfwGetGammaRamp(monitor%handle)
            if (.not. c_associated(c_ramp_ptr)) return

            call c_f_pointer(c_ramp_ptr, c_ramp)
            call c_f_pointer(c_ramp%red,   red,   [c_ramp%size])
            call c_f_pointer(c_ramp%green, green, [c_ramp%size])
            call c_f_pointer(c_ramp%blue,  blue,  [c_ramp%size])
            gammaramp%red   = from_ushort(red)
            gammaramp%green = from_ushort(green)
            gammaramp%blue  = from_ushort(blue)
        end function glfwGetGammaRamp

        recursive subroutine glfwSetGammaRamp(monitor, gammaramp)
            implicit none
            type(GLFWmonitor),   intent(in) :: monitor
            type(GLFWgammaramp), intent(in) :: gammaramp

            integer(kind=c_short), dimension(:), allocatable, target :: red, green, blue
            type(c_GLFWgammaramp),                            target :: c_ramp

            ! GLFW copies the ramps so local arrays are fine.
            if (allocated(gammaramp%red)) then
                red = to_ushort(gammaramp%red)
                c_ramp%red  = c_loc(red)
                c_ramp%size = int(size(red), kind=c_int)
            end if
            if (allocated(gammaramp%green)) then
                green = to_ushort(gammaramp%green)
                c_ramp%green = c_loc(green)
            end if
            if (allocated(gammaramp%blue)) then
                blue = to_ushort(gammaramp%blue)
                c_ramp%blue = c_loc(blue)
            end if

            call c_glfwSetGammaRamp(monitor%handle, c_loc(c_ramp))
        end subroutine glfwSetGammaRamp

        recursive subroutine glfwWindowHintString(hint, val)
            implicit none
            integer(kind=c_int),           intent(in) :: hint
            character(len=*, kind=c_char), intent(in) :: val

            call c_glfwWindowHintString(hint, f_c_string(val))
        end subroutine glfwWindowHintString

        recursive function glfwCreateWindow(width, height, title, monitor, share) result(window)
            implicit none
            integer(kind=c_int),           intent(in) :: width, height
            character(len=*, kind=c_char), intent(in) :: title
            type(GLFWmonitor), optional,   intent(in) :: monitor
            type(GLFWwindow),  optional,   intent(in) :: share
            type(GLFWwindow)                          :: window

            type(GLF90Wwindow), pointer :: new_window
            type(c_ptr) :: c_monitor, c_share, c_window
            c_monitor = c_null_ptr
            c_share = c_null_ptr

            if (present(monitor)) c_monitor = monitor%handle
            if (present(share)) then
                if (associated(share%internal)) c_share = share%internal%handle
            end if

            c_window = c_glfwCreateWindow(width, height, f_c_string(title), c_monitor, c_share)
            if (c_associated(c_window)) then
                allocate(new_window)
                new_window = GLF90Wwindow(handle = c_window)
                new_window%next => window_list_head
                window_list_head => new_window
                ! Store GLF90W's instance in the C user pointer
                call c_glfwSetWindowUserPointer(c_window, c_loc(new_window))

                window = GLFWwindow(internal = new_window)
            end if
        end function glfwCreateWindow

        recursive subroutine glfwDestroyWindow(window)
            implicit none
            type(GLFWwindow), intent(inout) :: window

            type(GLF90Wwindow), pointer :: current, previous

            if (.not. associated(window%internal)) return


            previous => null()
            current => window_list_head
            do
                if (.not. associated(current)) exit
                if (associated(window%internal, current)) exit
                previous => current
                current => current%next
            end do

            if (associated(current)) then
                if (associated(previous)) then
                    previous%next => current%next
                else
                    window_list_head => current%next
                end if

                call c_glfwDestroyWindow(current%handle)
                deallocate(current)
            end if

            nullify(window%internal)
        end subroutine glfwDestroyWindow

        recursive function glfwWindowShouldClose(window) result(closeflag)
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical                      :: closeflag

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            closeflag = merge(.false., .true., c_glfwWindowShouldClose(c_window) == GLFW_FALSE)
        end function glfwWindowShouldClose

        recursive subroutine glfwSetWindowShouldClose(window, val)
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: val

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetWindowShouldClose(c_window, merge(GLFW_TRUE, GLFW_FALSE, val))
        end subroutine glfwSetWindowShouldClose

        recursive function glfwGetWindowTitle(window) result(title)
            implicit none
            type(GLFWwindow), intent(in) :: window
            character(len=:), pointer    :: title

            type(c_ptr) :: c_title
            type(c_ptr) :: c_window

            c_window = window%internal%handle
            c_title = c_glfwGetWindowTitle(c_window)
            if (c_associated(c_title)) then
                call c_f_strpointer(c_title, title, c_strlen(c_title))
            else
                nullify(title)
            end if
        end function glfwGetWindowTitle

        recursive subroutine glfwSetWindowTitle(window, title)
            implicit none
            type(GLFWwindow),              intent(in) :: window
            character(len=*, kind=c_char), intent(in) :: title

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetWindowTitle(c_window, f_c_string(title))
        end subroutine glfwSetWindowTitle

        recursive subroutine glfwSetWindowIcon(window, images)
            implicit none
            type(GLFWwindow),                                intent(in) :: window
            type(GLFWimage), dimension(:), target, optional, intent(in) :: images

            type(c_GLFWimage), dimension(:), allocatable, target :: c_images
            integer :: i

            if (present(images)) then
                allocate(c_images(size(images)))
                do i = 1, size(images)
                    c_images(i) = glf90wMakeCImage(images(i))
                end do

                call c_glfwSetWindowIcon(window%internal%handle, size(c_images), c_loc(c_images))
            else
                call c_glfwSetWindowIcon(window%internal%handle, 0, c_null_ptr)
            end if
        end subroutine glfwSetWindowIcon

        recursive subroutine glfwGetWindowPos(window, x, y)
            implicit none
            type(GLFWwindow),              intent(in)  :: window
            integer(kind=c_int), optional, intent(out) :: x, y

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwGetWindowPos(c_window, x, y)
        end subroutine glfwGetWindowPos

        recursive subroutine glfwSetWindowPos(window, x, y)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: x, y

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetWindowPos(c_window, x, y)
        end subroutine glfwSetWindowPos

        recursive subroutine glfwGetWindowSize(window, width, height)
            implicit none
            type(GLFWwindow),              intent(in)  :: window
            integer(kind=c_int), optional, intent(out) :: width, height

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwGetWindowSize(c_window, width, height)
        end subroutine glfwGetWindowSize

        recursive subroutine glfwSetWindowSizeLimits(window, minwidth, minheight, maxwidth, maxheight)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: minwidth, minheight, maxwidth, maxheight

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetWindowSizeLimits(c_window, minwidth, minheight, maxwidth, maxheight)
        end subroutine glfwSetWindowSizeLimits

        recursive subroutine glfwSetWindowAspectRatio(window, numer, denom)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: numer, denom

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetWindowAspectRatio(c_window, numer, denom)
        end subroutine glfwSetWindowAspectRatio

        recursive subroutine glfwSetWindowSize(window, width, height)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: width, height

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetWindowSize(c_window, width, height)
        end subroutine glfwSetWindowSize

        recursive subroutine glfwGetFramebufferSize(window, width, height)
            implicit none
            type(GLFWwindow),              intent(in)  :: window
            integer(kind=c_int), optional, intent(out) :: width, height

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwGetFramebufferSize(c_window, width, height)
        end subroutine glfwGetFramebufferSize

        recursive subroutine glfwGetWindowFrameSize(window, left, top, right, bottom)
            implicit none
            type(GLFWwindow),              intent(in)  :: window
            integer(kind=c_int), optional, intent(out) :: left, top, right, bottom

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwGetWindowFrameSize(c_window, left, top, right, bottom)
        end subroutine glfwGetWindowFrameSize

        recursive subroutine glfwGetWindowContentScale(window, xscale, yscale)
            implicit none
            type(GLFWwindow),             intent(in)  :: window
            real(kind=c_float), optional, intent(out) :: xscale, yscale

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwGetWindowContentScale(c_window, xscale, yscale)
        end subroutine glfwGetWindowContentScale

        recursive function glfwGetWindowOpacity(window) result(opacity)
            implicit none
            type(GLFWwindow), intent(in) :: window
            real(kind=c_float)           :: opacity

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            opacity = c_glfwGetWindowOpacity(c_window)
        end function glfwGetWindowOpacity

        recursive subroutine glfwSetWindowOpacity(window, opacity)
            implicit none
            type(GLFWwindow),   intent(in) :: window
            real(kind=c_float), intent(in) :: opacity

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetWindowOpacity(c_window, opacity)
        end subroutine glfwSetWindowOpacity

        recursive subroutine glfwIconifyWindow(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwIconifyWindow(c_window)
        end subroutine glfwIconifyWindow

        recursive subroutine glfwRestoreWindow(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwRestoreWindow(c_window)
        end subroutine glfwRestoreWindow

        recursive subroutine glfwMaximizeWindow(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwMaximizeWindow(c_window)
        end subroutine glfwMaximizeWindow

        recursive subroutine glfwShowWindow(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwShowWindow(c_window)
        end subroutine glfwShowWindow

        recursive subroutine glfwHideWindow(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwHideWindow(c_window)
        end subroutine glfwHideWindow

        recursive subroutine glfwFocusWindow(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwFocusWindow(c_window)
        end subroutine glfwFocusWindow

        recursive subroutine glfwRequestWindowAttention(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwRequestWindowAttention(c_window)
        end subroutine glfwRequestWindowAttention

        recursive function glfwGetWindowMonitor(window) result(monitor)
            implicit none
            type(GLFWwindow), intent(in) :: window
            type(GLFWmonitor)            :: monitor

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            monitor = GLFWmonitor(handle = c_glfwGetWindowMonitor(c_window))
        end function glfwGetWindowMonitor

        recursive subroutine glfwSetWindowMonitor(window, monitor, x, y, width, height, refresh_rate)
            implicit none
            type(GLFWwindow),            intent(in) :: window
            type(GLFWmonitor), optional, intent(in) :: monitor
            integer(kind=c_int),         intent(in) :: x, y, width, height, refresh_rate

            type(c_ptr) :: c_monitor
            type(c_ptr) :: c_window

            c_monitor = c_null_ptr
            if (present(monitor)) c_monitor = monitor%handle

            c_window = window%internal%handle
            call c_glfwSetWindowMonitor(c_window, c_monitor, x, y, width, height, refresh_rate)
        end subroutine glfwSetWindowMonitor

        recursive function glfwGetWindowAttrib(window, attrib) result(val)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: attrib
            integer(kind=c_int)             :: val

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            val = c_glfwGetWindowAttrib(c_window, attrib)
        end function glfwGetWindowAttrib

        recursive subroutine glfwSetWindowAttrib(window, attrib, val)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: attrib
            integer(kind=c_int), intent(in) :: val

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetWindowAttrib(c_window, attrib, val)
        end subroutine glfwSetWindowAttrib

        recursive subroutine glfwSetWindowUserPointer(window, user_pointer)
            implicit none
            type(GLFWwindow), intent(in) :: window
            type(c_ptr),      intent(in) :: user_pointer

            window%internal%user_pointer = user_pointer
        end subroutine glfwSetWindowUserPointer

        recursive function glfwGetWindowUserPointer(window) result(user_pointer)
            implicit none
            type(GLFWwindow), intent(in) :: window
            type(c_ptr)                  :: user_pointer

            user_pointer = window%internal%user_pointer
        end function glfwGetWindowUserPointer

        recursive function glf90wGetWindowHandle(window) result(handle)
            implicit none
            type(GLFWwindow), intent(in) :: window
            type(c_ptr)                  :: handle

            handle = c_null_ptr
            if (associated(window%internal)) handle = window%internal%handle
        end function glf90wGetWindowHandle

        recursive subroutine glfwSetWindowPosCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)          :: window
            procedure(GLFWwindowposfun), optional :: callback
            procedure(GLFWwindowposfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%pos
            if (present(callback)) then
                unused = c_glfwSetWindowPosCallback(c_window, c_funloc(glf90wWindowPosWrapper))
                window%internal%pos => callback
            else
                unused = c_glfwSetWindowPosCallback(c_window, c_null_funptr)
                window%internal%pos => null()
            end if
        end subroutine glfwSetWindowPosCallback

        recursive subroutine glfwSetWindowSizeCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)           :: window
            procedure(GLFWwindowsizefun), optional :: callback
            procedure(GLFWwindowsizefun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%size
            if (present(callback)) then
                unused = c_glfwSetWindowSizeCallback(c_window, c_funloc(glf90wWindowSizeWrapper))
                window%internal%size => callback
            else
                unused = c_glfwSetWindowSizeCallback(c_window, c_null_funptr)
                window%internal%size => null()
            end if
        end subroutine glfwSetWindowSizeCallback

        recursive subroutine glfwSetWindowCloseCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)            :: window
            procedure(GLFWwindowclosefun), optional :: callback
            procedure(GLFWwindowclosefun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%close
            if (present(callback)) then
                unused = c_glfwSetWindowCloseCallback(c_window, c_funloc(glf90wWindowCloseWrapper))
                window%internal%close => callback
            else
                unused = c_glfwSetWindowCloseCallback(c_window, c_null_funptr)
                window%internal%close => null()
            end if
        end subroutine glfwSetWindowCloseCallback

        recursive subroutine glfwSetWindowRefreshCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)              :: window
            procedure(GLFWwindowrefreshfun), optional :: callback
            procedure(GLFWwindowrefreshfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%refresh
            if (present(callback)) then
                unused = c_glfwSetWindowRefreshCallback(c_window, c_funloc(glf90wWindowRefreshWrapper))
                window%internal%refresh => callback
            else
                unused = c_glfwSetWindowRefreshCallback(c_window, c_null_funptr)
                window%internal%refresh => null()
            end if
        end subroutine glfwSetWindowRefreshCallback

        recursive subroutine glfwSetWindowFocusCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)            :: window
            procedure(GLFWwindowfocusfun), optional :: callback
            procedure(GLFWwindowfocusfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%focus
            if (present(callback)) then
                unused = c_glfwSetWindowFocusCallback(c_window, c_funloc(glf90wWindowFocusWrapper))
                window%internal%focus => callback
            else
                unused = c_glfwSetWindowFocusCallback(c_window, c_null_funptr)
                window%internal%focus => null()
            end if
        end subroutine glfwSetWindowFocusCallback

        recursive subroutine glfwSetWindowIconifyCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)              :: window
            procedure(GLFWwindowiconifyfun), optional :: callback
            procedure(GLFWwindowiconifyfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%iconify
            if (present(callback)) then
                unused = c_glfwSetWindowIconifyCallback(c_window, c_funloc(glf90wWindowIconifyWrapper))
                window%internal%iconify => callback
            else
                unused = c_glfwSetWindowIconifyCallback(c_window, c_null_funptr)
                window%internal%iconify => null()
            end if
        end subroutine glfwSetWindowIconifyCallback

        recursive subroutine glfwSetWindowMaximizeCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)               :: window
            procedure(GLFWwindowmaximizefun), optional :: callback
            procedure(GLFWwindowmaximizefun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%maximize
            if (present(callback)) then
                unused = c_glfwSetWindowMaximizeCallback(c_window, c_funloc(glf90wWindowMaximizeWrapper))
                window%internal%maximize => callback
            else
                unused = c_glfwSetWindowMaximizeCallback(c_window, c_null_funptr)
                window%internal%maximize => null()
            end if
        end subroutine glfwSetWindowMaximizeCallback

        recursive subroutine glfwSetFramebufferSizeCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)                :: window
            procedure(GLFWframebuffersizefun), optional :: callback
            procedure(GLFWframebuffersizefun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%framebuffer_size
            if (present(callback)) then
                unused = c_glfwSetFramebufferSizeCallback(c_window, c_funloc(glf90wFramebufferSizeWrapper))
                window%internal%framebuffer_size => callback
            else
                unused = c_glfwSetFramebufferSizeCallback(c_window, c_null_funptr)
                window%internal%framebuffer_size => null()
            end if
        end subroutine glfwSetFramebufferSizeCallback

        recursive subroutine glfwSetWindowContentScaleCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)                   :: window
            procedure(GLFWwindowcontentscalefun), optional :: callback
            procedure(GLFWwindowcontentscalefun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%content_scale
            if (present(callback)) then
                unused = c_glfwSetWindowContentScaleCallback(c_window, c_funloc(glf90wWindowContentScaleWrapper))
                window%internal%content_scale => callback
            else
                unused = c_glfwSetWindowContentScaleCallback(c_window, c_null_funptr)
                window%internal%content_scale => null()
            end if
        end subroutine glfwSetWindowContentScaleCallback

        recursive function glfwGetInputMode(window, mode) result(val)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: mode
            integer(kind=c_int)             :: val

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            val = c_glfwGetInputMode(c_window, mode)
        end function glfwGetInputMode

        recursive subroutine glfwSetInputMode(window, mode, val)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: mode
            integer(kind=c_int), intent(in) :: val

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetInputMode(c_window, mode, val)
        end subroutine glfwSetInputMode

        recursive function glfwRawMouseMotionSupported() result(supported)
            implicit none
            logical :: supported

            supported = merge(.false., .true., c_glfwRawMouseMotionSupported() == GLFW_FALSE)
        end function glfwRawMouseMotionSupported

        recursive function glfwGetKeyName(key, scancode) result(name)
            implicit none
            integer(kind=c_int), intent(in)        :: key
            integer(kind=c_int), intent(in)        :: scancode
            character(len=:, kind=c_char), pointer :: name

            type(c_ptr) :: c_name

            c_name = c_glfwGetKeyName(key, scancode)
            if (c_associated(c_name)) then
                call c_f_strpointer(c_name, name, c_strlen(c_name))
            else
                nullify(name)
            end if
        end function glfwGetKeyName

        recursive function glfwGetKey(window, key) result(status)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: key
            integer(kind=c_int)             :: status

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            status = c_glfwGetKey(c_window, key)
        end function glfwGetKey

        recursive function glfwGetMouseButton(window, button) result(status)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer(kind=c_int), intent(in) :: button
            integer(kind=c_int)             :: status

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            status = c_glfwGetMouseButton(c_window, button)
        end function glfwGetMouseButton

        recursive subroutine glfwGetCursorPos(window, x, y)
            implicit none
            type(GLFWwindow),              intent(in)  :: window
            real(kind=c_double), optional, intent(out) :: x, y

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwGetCursorPos(c_window, x, y)
        end subroutine glfwGetCursorPos

        recursive subroutine glfwSetCursorPos(window, x, y)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            real(kind=c_double), intent(in) :: x, y

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSetCursorPos(c_window, x, y)
        end subroutine glfwSetCursorPos

        recursive function glfwCreateCursor(image, xhot, yhot) result(cursor)
            implicit none
            type(GLFWimage), target, intent(in) :: image
            integer(kind=c_int),     intent(in) :: xhot, yhot
            type(GLFWcursor)                    :: cursor

            cursor = GLFWcursor(handle = c_glfwCreateCursor(glf90wMakeCImage(image), xhot, yhot))
        end function glfwCreateCursor

        recursive function glfwCreateStandardCursor(cursor_shape) result(cursor)
            implicit none
            integer(kind=c_int), intent(in) :: cursor_shape
            type(GLFWcursor)                :: cursor

            cursor = GLFWcursor(handle = c_glfwCreateStandardCursor(cursor_shape))
        end function glfwCreateStandardCursor

        recursive subroutine glfwDestroyCursor(cursor)
            implicit none
            type(GLFWcursor), intent(in) :: cursor

            call c_glfwDestroyCursor(cursor%handle)
        end subroutine glfwDestroyCursor

        recursive subroutine glfwSetCursor(window, cursor)
            implicit none
            type(GLFWwindow), intent(in) :: window
            type(GLFWcursor), optional, intent(in) :: cursor

            type(c_ptr) :: c_cursor
            type(c_ptr) :: c_window

            c_cursor = c_null_ptr
            if (present(cursor)) c_cursor = cursor%handle

            c_window = window%internal%handle
            call c_glfwSetCursor(c_window, c_cursor)
        end subroutine glfwSetCursor

        recursive subroutine glfwSetKeyCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)     :: window
            procedure(GLFWkeyfun), optional  :: callback
            procedure(GLFWkeyfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%key
            if (present(callback)) then
                unused = c_glfwSetKeyCallback(c_window, c_funloc(glf90wKeyWrapper))
                window%internal%key => callback
            else
                unused = c_glfwSetKeyCallback(c_window, c_null_funptr)
                window%internal%key => null()
            end if
        end subroutine glfwSetKeyCallback

        recursive subroutine glfwSetCharCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)     :: window
            procedure(GLFWcharfun), optional :: callback
            procedure(GLFWcharfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%char
            if (present(callback)) then
                unused = c_glfwSetCharCallback(c_window, c_funloc(glf90wCharWrapper))
                window%internal%char => callback
            else
                unused = c_glfwSetCharCallback(c_window, c_null_funptr)
                window%internal%char => null()
            end if
        end subroutine glfwSetCharCallback

        recursive subroutine glfwSetCharModsCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)         :: window
            procedure(GLFWcharmodsfun), optional :: callback
            procedure(GLFWcharmodsfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%mods
            if (present(callback)) then
                unused = c_glfwSetCharModsCallback(c_window, c_funloc(glf90wCharModsWrapper))
                window%internal%mods => callback
            else
                unused = c_glfwSetCharModsCallback(c_window, c_null_funptr)
                window%internal%mods => null()
            end if
        end subroutine glfwSetCharModsCallback

        recursive subroutine glfwSetMouseButtonCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)            :: window
            procedure(GLFWmousebuttonfun), optional :: callback
            procedure(GLFWmousebuttonfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%mouse
            if (present(callback)) then
                unused = c_glfwSetMouseButtonCallback(c_window, c_funloc(glf90wMouseButtonWrapper))
                window%internal%mouse => callback
            else
                unused = c_glfwSetMouseButtonCallback(c_window, c_null_funptr)
                window%internal%mouse => null()
            end if
        end subroutine glfwSetMouseButtonCallback

        recursive subroutine glfwSetCursorPosCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)          :: window
            procedure(GLFWcursorposfun), optional :: callback
            procedure(GLFWcursorposfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%cursor_pos
            if (present(callback)) then
                unused = c_glfwSetCursorPosCallback(c_window, c_funloc(glf90wCursorPosWrapper))
                window%internal%cursor_pos => callback
            else
                unused = c_glfwSetCursorPosCallback(c_window, c_null_funptr)
                window%internal%cursor_pos => null()
            end if
        end subroutine glfwSetCursorPosCallback

        recursive subroutine glfwSetCursorEnterCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)            :: window
            procedure(GLFWcursorenterfun), optional :: callback
            procedure(GLFWcursorenterfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%cursor_enter
            if (present(callback)) then
                unused = c_glfwSetCursorEnterCallback(c_window, c_funloc(glf90wCursorEnterWrapper))
                window%internal%cursor_enter => callback
            else
                unused = c_glfwSetCursorEnterCallback(c_window, c_null_funptr)
                window%internal%cursor_enter => null()
            end if
        end subroutine glfwSetCursorEnterCallback

        recursive subroutine glfwSetScrollCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)       :: window
            procedure(GLFWscrollfun), optional :: callback
            procedure(GLFWscrollfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%scroll
            if (present(callback)) then
                unused = c_glfwSetScrollCallback(c_window, c_funloc(glf90wScrollWrapper))
                window%internal%scroll => callback
            else
                unused = c_glfwSetScrollCallback(c_window, c_null_funptr)
                window%internal%scroll => null()
            end if
        end subroutine glfwSetScrollCallback

        recursive subroutine glfwSetDropCallback(window, callback, prev_callback)
            implicit none
            type(GLFWwindow), intent(in)     :: window
            procedure(GLFWdropfun), optional :: callback
            procedure(GLFWdropfun), pointer, optional, intent(out) :: prev_callback

            type(c_ptr) :: c_window
            type(c_funptr) :: unused

            c_window = window%internal%handle
            if (present(prev_callback)) prev_callback => window%internal%drop
            if (present(callback)) then
                unused = c_glfwSetDropCallback(c_window, c_funloc(glf90wDropWrapper))
                window%internal%drop => callback
            else
                unused = c_glfwSetDropCallback(c_window, c_null_funptr)
                window%internal%drop => null()
            end if
        end subroutine glfwSetDropCallback

        recursive function glfwJoystickPresent(jid) result(is_present)
            implicit none
            integer(kind=c_int), intent(in) :: jid
            logical                         :: is_present

            is_present = merge(.false., .true., c_glfwJoystickPresent(jid) == GLFW_FALSE)
        end function glfwJoystickPresent

        recursive function glfwGetJoystickAxes(jid) result(axes)
            implicit none
            integer(kind=c_int), intent(in)           :: jid
            real(kind=c_float), dimension(:), pointer :: axes

            type(c_ptr) :: c_axes
            integer(kind=c_int) :: count
            count = 0

            c_axes = c_glfwGetJoystickAxes(jid, count)
            if (c_associated(c_axes) .AND. count > 0) then
                call c_f_pointer(c_axes, axes, [count])
            else
                nullify(axes)
            end if
        end function glfwGetJoystickAxes

        recursive function glfwGetJoystickButtons(jid) result(states)
            implicit none
            integer(kind=c_int), intent(in)                    :: jid
            integer(kind=c_signed_char), dimension(:), pointer :: states

            integer(kind=c_int) :: count
            type(c_ptr) :: c_states

            c_states = c_glfwGetJoystickButtons(jid, count)
            if (c_associated(c_states) .AND. count > 0) then
                call c_f_pointer(c_states, states, [count])
            else
                nullify(states)
            end if
        end function glfwGetJoystickButtons

        recursive function glfwGetJoystickHats(jid) result(states)
            implicit none
            integer(kind=c_int), intent(in)                    :: jid
            integer(kind=c_signed_char), dimension(:), pointer :: states

            integer(kind=c_int) :: count
            type(c_ptr) :: c_states

            c_states = c_glfwGetJoystickHats(jid, count)
            if (c_associated(c_states) .AND. count > 0) then
                call c_f_pointer(c_states, states, [count])
            else
                nullify(states)
            end if
        end function glfwGetJoystickHats

        recursive function glfwGetJoystickName(jid) result(name)
            implicit none
            integer(kind=c_int), intent(in) :: jid
            character(len=:), pointer       :: name

            type(c_ptr) :: c_name

            c_name = c_glfwGetJoystickName(jid)
            if (c_associated(c_name)) then
                call c_f_strpointer(c_name, name, c_strlen(c_name))
            else
                nullify(name)
            end if
        end function glfwGetJoystickName

        recursive function glfwGetJoystickGUID(jid) result(guid)
            implicit none
            integer(kind=c_int), intent(in) :: jid
            character(len=:), pointer       :: guid

            type(c_ptr) :: c_guid

            c_guid = c_glfwGetJoystickGUID(jid)
            if (c_associated(c_guid)) then
                call c_f_strpointer(c_guid, guid, c_strlen(c_guid))
            else
                nullify(guid)
            end if
        end function glfwGetJoystickGUID

        recursive function glfwJoystickIsGamepad(jid) result(is_gamepad)
            implicit none
            integer(kind=c_int), intent(in) :: jid
            logical                         :: is_gamepad

            is_gamepad = merge(.false., .true., c_glfwJoystickIsGamepad(jid) == GLFW_FALSE)
        end function glfwJoystickIsGamepad

        recursive subroutine glfwSetJoystickCallback(callback, prev_callback)
            implicit none
            procedure(GLFWjoystickfun), optional :: callback
            procedure(GLFWjoystickfun), pointer, optional, intent(out) :: prev_callback

            type(c_funptr) :: unused

            if (present(prev_callback)) prev_callback => glf90wJoystickCallback
            if (present(callback)) then
                unused = c_glfwSetJoystickCallback(c_funloc(glf90wJoystickWrapper))
                glf90wJoystickCallback => callback
            else
                unused = c_glfwSetJoystickCallback(c_null_funptr)
                glf90wJoystickCallback => null()
            end if
        end subroutine glfwSetJoystickCallback

        recursive subroutine glfwUpdateGamepadMappings(mappings, ierr)
            implicit none
            character(len=*, kind=c_char), intent(in)  :: mappings
            integer, optional,             intent(out) :: ierr

            integer(kind=c_int) :: success

            success = c_glfwUpdateGamepadMappings(f_c_string(mappings))
            if (present(ierr)) ierr = merge(1, 0, success == GLFW_FALSE)
        end subroutine glfwUpdateGamepadMappings

        recursive function glfwGetGamepadName(jid) result(name)
            implicit none
            integer(kind=c_int), intent(in)        :: jid
            character(len=:, kind=c_char), pointer :: name

            type(c_ptr) :: c_name

            c_name = c_glfwGetGamepadName(jid)
            if (c_associated(c_name)) then
                call c_f_strpointer(c_name, name, c_strlen(c_name))
            else
                nullify(name)
            end if
        end function glfwGetGamepadName

        recursive subroutine glfwGetGamepadState(jid, state, ierr)
            implicit none
            integer(kind=c_int),    intent(in)  :: jid
            type(GLFWgamepadstate), intent(out) :: state
            integer, optional,      intent(out) :: ierr

            integer(kind=c_int) :: success

            success = c_glfwGetGamepadState(jid, state)
            if (present(ierr)) ierr = merge(1, 0, success == GLFW_FALSE)
        end subroutine glfwGetGamepadState

        recursive subroutine glfwSetClipboardString(window, string, asis)
            implicit none
            type(GLFWwindow), optional,    intent(in) :: window
            character(len=*, kind=c_char), intent(in) :: string
            logical, optional,             intent(in) :: asis

            type(c_ptr) :: c_window
            c_window = c_null_ptr

            if (present(window)) c_window = window%internal%handle
            call c_glfwSetClipboardString(c_window, f_c_string(string, asis=asis))
        end subroutine glfwSetClipboardString

        recursive function glfwGetClipboardString(window) result(string)
            implicit none
            type(GLFWwindow), optional, intent(in) :: window
            character(len=:, kind=c_char), pointer :: string

            type(c_ptr) :: c_window
            type(c_ptr) :: c_string

            c_window = c_null_ptr
            if (present(window)) c_window = window%internal%handle

            c_string = c_glfwGetClipboardString(c_window)
            if (c_associated(c_string)) then
                call c_f_strpointer(c_string, string, c_strlen(c_string))
            else
                nullify(string)
            end if
        end function glfwGetClipboardString

        recursive subroutine glfwMakeContextCurrent(window)
            implicit none
            type(GLFWwindow), optional, intent(in) :: window

            type(c_ptr) :: c_window

            if (present(window)) then
                c_window = window%internal%handle
                call c_glfwMakeContextCurrent(c_window)
            else
                call c_glfwMakeContextCurrent(c_null_ptr)
            end if
        end subroutine glfwMakeContextCurrent

        recursive function glfwGetCurrentContext() result(window)
            implicit none
            type(GLFWwindow) :: window
            
            type(c_ptr) :: c_window

            c_window = c_glfwGetCurrentContext()
            window = GLFWwindow(internal = find_window(c_window))
        end function glfwGetCurrentContext

        recursive subroutine glfwSwapBuffers(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            call c_glfwSwapBuffers(c_window)
        end subroutine glfwSwapBuffers

        recursive function glfwExtensionSupported(extension) result(supported)
            implicit none
            character(len=*, kind=c_char), intent(in) :: extension
            logical                                   :: supported

            supported = merge(.false., .true., c_glfwExtensionSupported(f_c_string(extension)) == GLFW_FALSE)
        end function glfwExtensionSupported

        recursive function glfwGetProcAddress(procname) result(procaddr)
            implicit none
            character(len=*, kind=c_char), intent(in) :: procname
            type(c_funptr)                            :: procaddr

            procaddr = c_glfwGetProcAddress(f_c_string(procname))
        end function glfwGetProcAddress

        recursive function glfwVulkanSupported() result(supported)
            implicit none
            logical :: supported

            supported = merge(.false., .true., c_glfwVulkanSupported() == GLFW_FALSE)
        end function glfwVulkanSupported

        recursive function glfwGetInstanceProcAddress(instance, procname) result(procaddr)
            implicit none
            type(c_ptr),                   intent(in) :: instance
            character(len=*, kind=c_char), intent(in) :: procname
            type(c_funptr)                            :: procaddr

            procaddr = c_glfwGetInstanceProcAddress(instance, f_c_string(procname))
        end function glfwGetInstanceProcAddress

        recursive function glfwGetPhysicalDevicePresentationSupport(instance, device, queuefamily) result(supported)
            implicit none
            type(c_ptr),             intent(in) :: instance
            type(c_ptr),             intent(in) :: device
            integer(kind=c_int32_t), intent(in) :: queuefamily
            logical                             :: supported

            supported = merge(.false., .true., &
                c_glfwGetPhysicalDevicePresentationSupport(instance, device, queuefamily) == GLFW_FALSE)
        end function glfwGetPhysicalDevicePresentationSupport

        ! TODO Vulkan types for allocator, surface, and result? 
        ! But also opaque pointer types for instance, device and what-not?
        ! This asks for a whole Vulkan Fortran binding OMG
        recursive function glfwCreateWindowSurface(instance, window, allocator, surface) result(res)
            implicit none
            type(c_ptr),                       intent(in)  :: instance
            type(GLFWwindow),                  intent(in)  :: window
            type(c_ptr),             optional, intent(in)  :: allocator
            integer(kind=c_int64_t),           intent(out) :: surface
            integer(kind=c_int) :: res

            type(c_ptr) :: c_window

            c_window = window%internal%handle
            if (present(allocator)) then
                res = c_glfwCreateWindowSurface(instance, c_window, allocator, surface)
            else
                res = c_glfwCreateWindowSurface(instance, c_window, c_null_ptr, surface)
            end if
        end function glfwCreateWindowSurface

        recursive function glfwGetRequiredInstanceExtensions() result(names)
            implicit none
            character(len=:, kind=c_char), dimension(:), allocatable :: names

            type(c_ptr) :: c_names
            integer(kind=c_int) :: count
            type(c_ptr), dimension(:), pointer :: c_array
            character(len=:, kind=c_char), pointer :: ptr
            integer(kind=c_size_t) :: max_length
            integer(kind=c_int) :: i

            c_names = c_glfwGetRequiredInstanceExtensions(count)
            if (count > 0) then
                call c_f_pointer(c_names, c_array, [count])
                max_length = 0
                do i = 1, count
                    max_length = max(max_length, c_strlen(c_array(i)))
                end do

                allocate(character(len=max_length, kind=c_char) :: names(count))
                do i = 1, count
                    call c_f_strpointer(c_array(i), ptr, c_strlen(c_array(i)))
                    names(i) = ptr
                end do
            else
                ! Vulkan unavailable or error: return an empty array, never an unallocated result
                allocate(character(len=0, kind=c_char) :: names(0))
            end if
        end function glfwGetRequiredInstanceExtensions


        ! ----------------------------------------------------------------------
        ! GLF90W Internal callback wrapper procedures & Type constructors
        ! ----------------------------------------------------------------------


        pure function glf90wImageFromArray(pixels) result(image)
            implicit none
            integer, dimension(:,:,:), intent(in) :: pixels
            type(GLFWimage)                       :: image

            image%pixels = to_uchar(pixels)
        end function glf90wImageFromArray

        function glf90wImageFromPtr(width, height, c_pixels) result(image)
            implicit none
            integer(kind=c_int), intent(in) :: width, height
            type(c_ptr),         intent(in) :: c_pixels
            type(GLFWimage)                 :: image

            integer(kind=c_signed_char), dimension(:,:,:), pointer :: pixels

            if (c_associated(c_pixels)) then
                call c_f_pointer(c_pixels, pixels, [4, width, height])
                image%pixels = pixels
            end if
        end function glf90wImageFromPtr

        function glf90wMakeCImage(image) result(c_image)
            implicit none
            type(GLFWimage), target, intent(in) :: image
            type(c_GLFWimage)                   :: c_image

            if (allocated(image%pixels)) then
                c_image = c_GLFWimage(width  = int(size(image%pixels, 2), kind=c_int), &
                                      height = int(size(image%pixels, 3), kind=c_int), &
                                      pixels = c_loc(image%pixels))
            else
                c_image = c_GLFWimage()
            end if
        end function glf90wMakeCImage

        ! NOTE In principle, the wrappers are not associated to GLFW if the callbacks are NULL()
        ! Therefore there shouldn't be a need to check "associated(glf90wSomeCallback)"
        ! But remember to check here if something goes wrong (?)

        recursive subroutine glf90wErrorWrapper(error_code, desc_ptr) bind(C)
            implicit none
            integer(kind=c_int), value, intent(in) :: error_code
            type(c_ptr),         value, intent(in) :: desc_ptr

            integer(kind=c_int) :: f_error_code
            character(len=:, kind=c_char), pointer :: f_desc
            f_error_code = error_code

            call c_f_strpointer(desc_ptr, f_desc, c_strlen(desc_ptr))
            call glf90wErrorCallback(f_error_code, f_desc)
        end subroutine glf90wErrorWrapper

        recursive subroutine glf90wWindowPosWrapper(c_window, x, y) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: x, y

            type(GLF90Wwindow), pointer :: window
            integer(kind=c_int) :: f_x, f_y
            f_x = x
            f_y = y

            window => callback_window(c_window)
            call window%pos(GLFWwindow(internal = window), f_x, f_y)
        end subroutine glf90wWindowPosWrapper

        recursive subroutine glf90wWindowSizeWrapper(c_window, width, height) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: width, height

            type(GLF90Wwindow), pointer :: window
            integer(kind=c_int) :: f_width, f_height
            f_width = width
            f_height = height

            window => callback_window(c_window)
            call window%size(GLFWwindow(internal = window), f_width, f_height)
        end subroutine glf90wWindowSizeWrapper

        recursive subroutine glf90wWindowCloseWrapper(c_window) bind(C)
            implicit none
            type(c_ptr), value, intent(in) :: c_window

            type(GLF90Wwindow), pointer :: window

            window => callback_window(c_window)
            call window%close(GLFWwindow(internal = window))
        end subroutine glf90wWindowCloseWrapper

        recursive subroutine glf90wWindowRefreshWrapper(c_window) bind(C)
            implicit none
            type(c_ptr), value, intent(in) :: c_window

            type(GLF90Wwindow), pointer :: window

            window => callback_window(c_window)
            call window%refresh(GLFWwindow(internal = window))
        end subroutine glf90wWindowRefreshWrapper

        recursive subroutine glf90wWindowFocusWrapper(c_window, focused) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: focused

            type(GLF90Wwindow), pointer :: window

            window => callback_window(c_window)
            call window%focus(GLFWwindow(internal = window), merge(.false., .true., focused == GLFW_FALSE))
        end subroutine glf90wWindowFocusWrapper

        recursive subroutine glf90wWindowIconifyWrapper(c_window, iconified) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: iconified

            type(GLF90Wwindow), pointer :: window

            window => callback_window(c_window)
            call window%iconify(GLFWwindow(internal = window), merge(.false., .true., iconified == GLFW_FALSE))
        end subroutine glf90wWindowIconifyWrapper

        recursive subroutine glf90wWindowMaximizeWrapper(c_window, maximized) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: maximized

            type(GLF90Wwindow), pointer :: window

            window => callback_window(c_window)
            call window%maximize(GLFWwindow(internal = window), merge(.false., .true., maximized == GLFW_FALSE))
        end subroutine glf90wWindowMaximizeWrapper

        recursive subroutine glf90wFramebufferSizeWrapper(c_window, width, height) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: width, height

            type(GLF90Wwindow), pointer :: window
            integer(kind=c_int) :: f_width, f_height
            f_width = width
            f_height = height

            window => callback_window(c_window)
            call window%framebuffer_size(GLFWwindow(internal = window), f_width, f_height)
        end subroutine glf90wFramebufferSizeWrapper

        recursive subroutine glf90wWindowContentScaleWrapper(c_window, xscale, yscale) bind(C)
            implicit none
            type(c_ptr),        value, intent(in) :: c_window
            real(kind=c_float), value, intent(in) :: xscale, yscale

            type(GLF90Wwindow), pointer :: window
            real(kind=c_float) :: f_xscale, f_yscale
            f_xscale = xscale
            f_yscale = yscale

            window => callback_window(c_window)
            call window%content_scale(GLFWwindow(internal = window), f_xscale, f_yscale)
        end subroutine glf90wWindowContentScaleWrapper

        recursive subroutine glf90wMouseButtonWrapper(c_window, button, action, mods) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: button, action, mods

            type(GLF90Wwindow), pointer :: window
            integer(kind=c_int) :: f_button, f_action, f_mods
            f_button = button
            f_action = action
            f_mods = mods

            window => callback_window(c_window)
            call window%mouse(GLFWwindow(internal = window), f_button, f_action, f_mods)
        end subroutine glf90wMouseButtonWrapper

        recursive subroutine glf90wCursorPosWrapper(c_window, x, y) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            real(kind=c_double), value, intent(in) :: x, y

            type(GLF90Wwindow), pointer :: window
            real(kind=c_double) :: f_x, f_y
            f_x = x
            f_y = y

            window => callback_window(c_window)
            call window%cursor_pos(GLFWwindow(internal = window), f_x, f_y)
        end subroutine glf90wCursorPosWrapper

        recursive subroutine glf90wCursorEnterWrapper(c_window, entered) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: entered

            type(GLF90Wwindow), pointer :: window

            window => callback_window(c_window)
            call window%cursor_enter(GLFWwindow(internal = window), merge(.false., .true., entered == GLFW_FALSE))
        end subroutine glf90wCursorEnterWrapper 

        recursive subroutine glf90wScrollWrapper(c_window, xoffset, yoffset) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            real(kind=c_double), value, intent(in) :: xoffset, yoffset

            type(GLF90Wwindow), pointer :: window
            real(kind=c_double) :: f_xoffset, f_yoffset
            f_xoffset = xoffset
            f_yoffset = yoffset

            window => callback_window(c_window)
            call window%scroll(GLFWwindow(internal = window), f_xoffset, f_yoffset)
        end subroutine glf90wScrollWrapper

        recursive subroutine glf90wKeyWrapper(c_window, key, scancode, action, mods) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: key, scancode, action, mods

            type(GLF90Wwindow), pointer :: window
            integer(kind=c_int) :: f_key, f_scancode, f_action, f_mods
            f_key = key
            f_scancode = scancode
            f_action = action
            f_mods = mods

            window => callback_window(c_window)
            call window%key(GLFWwindow(internal = window), f_key, f_scancode, f_action, f_mods)
        end subroutine glf90wKeyWrapper

        recursive subroutine glf90wCharWrapper(c_window, codepoint) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: codepoint

            type(GLF90Wwindow), pointer :: window
            integer(kind=c_int) :: f_codepoint
            f_codepoint = codepoint

            window => callback_window(c_window)
            call window%char(GLFWwindow(internal = window), f_codepoint)
        end subroutine glf90wCharWrapper

        recursive subroutine glf90wCharModsWrapper(c_window, codepoint, mods) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: c_window
            integer(kind=c_int), value, intent(in) :: codepoint, mods

            type(GLF90Wwindow), pointer :: window
            integer(kind=c_int) :: f_codepoint, f_mods
            f_codepoint = codepoint
            f_mods = mods

            window => callback_window(c_window)
            call window%mods(GLFWwindow(internal = window), f_codepoint, f_mods)
        end subroutine glf90wCharModsWrapper

        recursive subroutine glf90wDropWrapper(c_window, path_count, paths) bind(C)
            implicit none
            type(c_ptr),         value,         intent(in) :: c_window
            integer(kind=c_int), value,         intent(in) :: path_count
            type(c_ptr), dimension(path_count), intent(in) :: paths

            type(GLF90Wwindow), pointer :: window
            character(len=:, kind=c_char), dimension(:), allocatable :: path_array
            character(len=:, kind=c_char), pointer :: ptr
            integer(kind=c_size_t) :: max_length
            integer :: i

            max_length = 0
            do i = 1, path_count
                max_length = max(max_length, c_strlen(paths(i)))
            end do

            allocate(character(len=max_length, kind=c_char) :: path_array(path_count))
            do i = 1, path_count
                call c_f_strpointer(paths(i), ptr, c_strlen(paths(i)))
                path_array(i) = ptr
            end do

            window => callback_window(c_window)
            call window%drop(GLFWwindow(internal = window), path_array)
        end subroutine glf90wDropWrapper

        recursive subroutine glf90wMonitorWrapper(monitor, event) bind(C)
            implicit none
            type(c_ptr),         value, intent(in) :: monitor
            integer(kind=c_int), value, intent(in) :: event

            integer(kind=c_int) :: f_event
            f_event = event

            call glf90wMonitorCallback(GLFWmonitor(handle = monitor), f_event)
        end subroutine glf90wMonitorWrapper


        recursive subroutine glf90wJoystickWrapper(jid, event) bind(C)
            implicit none
            integer(kind=c_int), value, intent(in) :: jid
            integer(kind=c_int), value, intent(in) :: event

            integer(kind=c_int) :: f_event
            f_event = event

            call glf90wJoystickCallback(jid, f_event)
        end subroutine glf90wJoystickWrapper


        ! Retrieves the GLF90Wwindow instance of a window that was created with GLF90W.
        recursive function callback_window(c_window) result(window)
            implicit none
            type(c_ptr), intent(in) :: c_window
            type(GLF90Wwindow), pointer :: window

            call c_f_pointer(c_glfwGetWindowUserPointer(c_window), window)
        end function callback_window

        ! Searches the window list for a C handle.
        ! Safe if a handle was not created by GLF90W.
        recursive function find_window(c_window) result(glf90w_window)
            implicit none
            type(c_ptr), intent(in) :: c_window
            type(GLF90Wwindow), pointer :: glf90w_window

            glf90w_window => window_list_head
            do
                if (.not. associated(glf90w_window)) exit
                if (c_associated(glf90w_window%handle, c_window)) exit
                glf90w_window => glf90w_window%next
            end do
        end function find_window


        ! ----------------------------------------------------------------------
        ! GLF90W Pointer semantic for GLFW opaque pointer types
        ! ----------------------------------------------------------------------


        pure function associated_opaque(pointer, target) result(is_associated)
            implicit none
            class(c_opaque_ptr),           intent(in) :: pointer
            class(c_opaque_ptr), optional, intent(in) :: target
            logical                                   :: is_associated

            if (present(target)) then
                is_associated = c_associated(pointer%handle, target%handle)
            else
                is_associated = c_associated(pointer%handle)
            end if
        end function associated_opaque

        pure function associated_window(pointer, target) result(is_associated)
            implicit none
            class(GLFWwindow),           intent(in) :: pointer
            class(GLFWwindow), optional, intent(in) :: target
            logical                                 :: is_associated

            if (associated(pointer%internal)) then
                if (present(target)) then
                    if (associated(target%internal)) then
                        is_associated = c_associated(pointer%internal%handle, target%internal%handle)
                    else
                        is_associated = .false.
                    end if
                else
                    is_associated = c_associated(pointer%internal%handle)
                end if
            else
                is_associated = .false.
            end if
        end function associated_window

        pure function same_handle(a, b) result(same)
            implicit none
            type(c_ptr), intent(in) :: a, b
            logical                 :: same

            if (c_associated(a)) then
                same = c_associated(a, b)
            else
                same = .not. c_associated(b)
            end if
        end function same_handle

        pure function window_handle(window) result(handle)
            implicit none
            type(GLFWwindow), intent(in) :: window
            type(c_ptr)                  :: handle

            handle = c_null_ptr
            if (associated(window%internal)) handle = window%internal%handle
        end function window_handle

        elemental function monitor_equal(a, b) result(equal)
            implicit none
            type(GLFWmonitor), intent(in) :: a, b
            logical                       :: equal

            equal = same_handle(a%handle, b%handle)
        end function monitor_equal

        elemental function monitor_not_equal(a, b) result(not_equal)
            implicit none
            type(GLFWmonitor), intent(in) :: a, b
            logical                       :: not_equal

            not_equal = .not. same_handle(a%handle, b%handle)
        end function monitor_not_equal

        elemental function window_equal(a, b) result(equal)
            implicit none
            type(GLFWwindow), intent(in) :: a, b
            logical                      :: equal

            equal = same_handle(window_handle(a), window_handle(b))
        end function window_equal

        elemental function window_not_equal(a, b) result(not_equal)
            implicit none
            type(GLFWwindow), intent(in) :: a, b
            logical                      :: not_equal

            not_equal = .not. same_handle(window_handle(a), window_handle(b))
        end function window_not_equal

        elemental function cursor_equal(a, b) result(equal)
            implicit none
            type(GLFWcursor), intent(in) :: a, b
            logical                      :: equal

            equal = same_handle(a%handle, b%handle)
        end function cursor_equal

        elemental function cursor_not_equal(a, b) result(not_equal)
            implicit none
            type(GLFWcursor), intent(in) :: a, b
            logical                      :: not_equal

            not_equal = .not. same_handle(a%handle, b%handle)
        end function cursor_not_equal


        ! ----------------------------------------------------------------------
        ! GLF90W C-interoperability procedures
        ! ----------------------------------------------------------------------

#ifndef GLF90W_USE_INTRINSIC_F_C_STRING
        ! Converts a Fortran character string to a C interoperable string (character array)
        pure function f_c_string(string, asis) result(c_string)
            implicit none
            character(len=*, kind=c_char), intent(in)                :: string
            logical, optional,             intent(in)                :: asis
            character(len=1, kind=c_char), dimension(:), allocatable :: c_string

            integer :: c_length
            integer :: i

            if (present(asis)) then
                if (asis) then
                    c_length = len(string) + 1
                else
                    c_length = len_trim(string) + 1
                end if
            else
                c_length = len_trim(string) + 1
            end if

            allocate(character(len=1, kind=c_char) :: c_string(c_length))
            ! Some compilers fail if simply doing string//c_null_char
            do i = 1, c_length-1
                c_string(i) = string(i:i)
            end do
            c_string(c_length) = c_null_char
        end function f_c_string
#endif

#ifndef GLF90W_USE_INTRINSIC_C_F_STRPOINTER
        ! Obtain a Fortran pointer to a C string (char*)
        recursive subroutine c_f_strpointer(cstrptr, fstrptr, nchars)
            implicit none
            type(c_ptr), target,       intent(in)  :: cstrptr
            character(len=:), pointer, intent(out) :: fstrptr
            integer(kind=c_size_t),    intent(in)  :: nchars
            character(len=nchars, kind=c_char), pointer :: cstrarray

            call c_f_pointer(cstrptr, cstrarray)
            fstrptr => cstrarray
        end subroutine c_f_strpointer
#endif

        ! Converts default integer with value 0-255 to c_signed_char with -128-127
        elemental function to_uchar(val) result(uchar)
            implicit none
            integer, intent(in)         :: val
            integer(kind=c_signed_char) :: uchar

            integer :: u

            u = modulo(val, 256)
            uchar = int(merge(u - 256, u, u > 127), kind=c_signed_char)
        end function to_uchar

        ! Inverse uchar operation (-128-127 -> 0-255)
        elemental function from_uchar(uchar) result(val)
            implicit none
            integer(kind=c_signed_char), intent(in) :: uchar
            integer                                 :: val

            val = modulo(int(uchar), 256)
        end function from_uchar

        ! Same as to_uchar for unsigned short (0-65535 -> -32768-32767)
        elemental function to_ushort(val) result(ushort)
            implicit none
            integer(kind=c_int), intent(in) :: val
            integer(kind=c_short)           :: ushort

            integer(kind=c_int) :: u

            u = modulo(val, 65536_c_int)
            ushort = int(merge(u - 65536_c_int, u, u > 32767_c_int), kind=c_short)
        end function to_ushort

        ! Inverse ushort operation (-32768-32767 -> 0-65535)
        elemental function from_ushort(ushort) result(val)
            implicit none
            integer(kind=c_short), intent(in) :: ushort
            integer(kind=c_int)               :: val

            val = modulo(int(ushort, kind=c_int), 65536_c_int)
        end function from_ushort

end module glf90w
!! -----------------
!! GLF90W is provided under the zlib licence
!!
!! Copyright (C) 2024 Gaétan J.A.M. Jalin
!!
!! This software is provided 'as-is', without any express or implied
!! warranty.  In no event will the authors be held liable for any damages
!! arising from the use of this software.
!!
!! Permission is granted to anyone to use this software for any purpose,
!! including commercial applications, and to alter it and redistribute it
!! freely, subject to the following restrictions:
!!
!!    1. The origin of this software must not be misrepresented; you must not
!!    claim that you wrote the original software. If you use this software
!!    in a product, an acknowledgment in the product documentation would be
!!    appreciated but is not required.
!!
!!    2. Altered source versions must be plainly marked as such, and must not be
!!    misrepresented as being the original software.
!!
!!    3. This notice may not be removed or altered from any source distribution.
!! -----------------

