! Event linter (based on GLFW tests/events.c)
!
! Hooks every available callback and prints its arguments.
! Close the window to quit.
program events
    use, intrinsic :: iso_fortran_env
    use glf90w

    implicit none
    type(GLFWwindow) :: window
    type(GLFWmonitor), dimension(:), allocatable :: monitors
    integer :: ierr, i
    integer :: counter = 0

    call glfwSetErrorCallback(error_callback)

    call glfwInit(ierr)
    if (ierr /= 0) stop 'Error whilst initialising GLFW'

    monitors = glfwGetMonitors()
    print '(''Found '',I0,'' monitor(s):'')', size(monitors)
    do i = 1, size(monitors)
        print '(2X,A)', glfwGetMonitorName(monitors(i))
    end do

    call glfwSetMonitorCallback(monitor_callback)
    call glfwSetJoystickCallback(joystick_callback)

    ! No OpenGL context needed, nothing is drawn
    call glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API)
    window = glfwCreateWindow(640, 480, 'Event Linter')
    if (.not. associated(window)) then
        call glfwTerminate()
        stop 'Error whilst creating window'
    end if

    call glfwSetWindowPosCallback(window, window_pos_callback)
    call glfwSetWindowSizeCallback(window, window_size_callback)
    call glfwSetFramebufferSizeCallback(window, framebuffer_size_callback)
    call glfwSetWindowContentScaleCallback(window, window_content_scale_callback)
    call glfwSetWindowCloseCallback(window, window_close_callback)
    call glfwSetWindowRefreshCallback(window, window_refresh_callback)
    call glfwSetWindowFocusCallback(window, window_focus_callback)
    call glfwSetWindowIconifyCallback(window, window_iconify_callback)
    call glfwSetWindowMaximizeCallback(window, window_maximize_callback)
    call glfwSetMouseButtonCallback(window, mouse_button_callback)
    call glfwSetCursorPosCallback(window, cursor_position_callback)
    call glfwSetCursorEnterCallback(window, cursor_enter_callback)
    call glfwSetScrollCallback(window, scroll_callback)
    call glfwSetKeyCallback(window, key_callback)
    call glfwSetCharCallback(window, char_callback)
    call glfwSetCharModsCallback(window, char_mods_callback)
    call glfwSetDropCallback(window, drop_callback)

    print '(A)', 'Main loop starting'

    do
        call glfwWaitEvents()
        if (glfwWindowShouldClose(window)) exit
    end do

    call glfwDestroyWindow(window)
    call glfwTerminate()

    contains

        ! Callbacks are internal procedures of the main program, which never
        ! returns, so they stay valid for the whole run

        ! Event number and time prefix of each printed line
        function header() result(str)
            implicit none
            character(len=:), allocatable :: str
            character(len=32) :: buffer

            counter = counter + 1
            write(buffer, '(Z8.8,'' at '',F0.3,'':'')') counter, glfwGetTime()
            str = trim(buffer)
        end function header

        function mods_string(mods) result(str)
            implicit none
            integer, intent(in) :: mods
            character(len=:), allocatable   :: str

            str = ''
            if (iand(mods, GLFW_MOD_SHIFT)     /= 0) str = str // ' shift'
            if (iand(mods, GLFW_MOD_CONTROL)   /= 0) str = str // ' control'
            if (iand(mods, GLFW_MOD_ALT)       /= 0) str = str // ' alt'
            if (iand(mods, GLFW_MOD_SUPER)     /= 0) str = str // ' super'
            if (iand(mods, GLFW_MOD_CAPS_LOCK) /= 0) str = str // ' capslock-on'
            if (iand(mods, GLFW_MOD_NUM_LOCK)  /= 0) str = str // ' numlock-on'
            if (len(str) == 0) str = ' no mods'
        end function mods_string

        function action_string(action) result(str)
            implicit none
            integer, intent(in) :: action
            character(len=:), allocatable   :: str

            select case (action)
            case (GLFW_PRESS)
                str = 'pressed'
            case (GLFW_RELEASE)
                str = 'released'
            case (GLFW_REPEAT)
                str = 'repeated'
            case default
                str = 'caused unknown action'
            end select
        end function action_string

        function button_string(button) result(str)
            implicit none
            integer, intent(in) :: button
            character(len=:), allocatable   :: str
            character(len=12) :: buffer

            select case (button)
            case (GLFW_MOUSE_BUTTON_LEFT)
                str = 'left'
            case (GLFW_MOUSE_BUTTON_RIGHT)
                str = 'right'
            case (GLFW_MOUSE_BUTTON_MIDDLE)
                str = 'middle'
            case default
                write(buffer, '(I0)') button
                str = trim(buffer)
            end select
        end function button_string

        ! Encodes a Unicode codepoint as UTF-8
        function utf8(codepoint) result(str)
            implicit none
            integer, intent(in) :: codepoint
            character(len=:), allocatable   :: str

            if (codepoint < int(z'80')) then
                str = achar(codepoint)
            else if (codepoint < int(z'800')) then
                str = achar(ior(int(z'C0'), ishft(codepoint, -6))) &
                   // achar(ior(int(z'80'), iand(codepoint, int(z'3F'))))
            else if (codepoint < int(z'10000')) then
                str = achar(ior(int(z'E0'), ishft(codepoint, -12))) &
                   // achar(ior(int(z'80'), iand(ishft(codepoint, -6), int(z'3F')))) &
                   // achar(ior(int(z'80'), iand(codepoint, int(z'3F'))))
            else
                str = achar(ior(int(z'F0'), ishft(codepoint, -18))) &
                   // achar(ior(int(z'80'), iand(ishft(codepoint, -12), int(z'3F')))) &
                   // achar(ior(int(z'80'), iand(ishft(codepoint, -6), int(z'3F')))) &
                   // achar(ior(int(z'80'), iand(codepoint, int(z'3F'))))
            end if
        end function utf8

        subroutine error_callback(code, desc)
            implicit none
            integer, intent(in) :: code
            character(len=*), intent(in) :: desc

            print '(''Error 0x'',Z0,'': '',A)', code, desc
        end subroutine error_callback

        subroutine window_pos_callback(window, x, y)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: x, y

            print '(A,'' Window position: '',I0,'' '',I0)', header(), x, y
        end subroutine window_pos_callback

        subroutine window_size_callback(window, width, height)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: width, height

            print '(A,'' Window size: '',I0,'' '',I0)', header(), width, height
        end subroutine window_size_callback

        subroutine framebuffer_size_callback(window, width, height)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: width, height

            print '(A,'' Framebuffer size: '',I0,'' '',I0)', header(), width, height
        end subroutine framebuffer_size_callback

        subroutine window_content_scale_callback(window, xscale, yscale)
            implicit none
            type(GLFWwindow),   intent(in) :: window
            real, intent(in) :: xscale, yscale

            print '(A,'' Window content scale: '',F0.3,'' '',F0.3)', header(), xscale, yscale
        end subroutine window_content_scale_callback

        subroutine window_close_callback(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            print '(A,'' Window close'')', header()
        end subroutine window_close_callback

        subroutine window_refresh_callback(window)
            implicit none
            type(GLFWwindow), intent(in) :: window

            print '(A,'' Window refresh'')', header()
        end subroutine window_refresh_callback

        subroutine window_focus_callback(window, focused)
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: focused

            print '(A,'' Window '',A)', header(), trim(merge('focused  ', 'defocused', focused))
        end subroutine window_focus_callback

        subroutine window_iconify_callback(window, iconified)
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: iconified

            print '(A,'' Window was '',A)', header(), trim(merge('iconified  ', 'uniconified', iconified))
        end subroutine window_iconify_callback

        subroutine window_maximize_callback(window, maximized)
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: maximized

            print '(A,'' Window was '',A)', header(), trim(merge('maximized  ', 'unmaximized', maximized))
        end subroutine window_maximize_callback

        subroutine mouse_button_callback(window, button, action, mods)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: button, action, mods

            print '(A,'' Mouse button '',A,'' was '',A,'' with'',A)', header(), button_string(button), &
                action_string(action), mods_string(mods)
        end subroutine mouse_button_callback

        subroutine cursor_position_callback(window, x, y)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            real(kind=real64), intent(in) :: x, y

            print '(A,'' Cursor position: '',F0.3,'' '',F0.3)', header(), x, y
        end subroutine cursor_position_callback

        subroutine cursor_enter_callback(window, entered)
            implicit none
            type(GLFWwindow), intent(in) :: window
            logical,          intent(in) :: entered

            print '(A,'' Cursor '',A)', header(), trim(merge('entered', 'left   ', entered))
        end subroutine cursor_enter_callback

        subroutine scroll_callback(window, xoffset, yoffset)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            real(kind=real64), intent(in) :: xoffset, yoffset

            print '(A,'' Scroll: '',F0.3,'' '',F0.3)', header(), xoffset, yoffset
        end subroutine scroll_callback

        subroutine key_callback(window, key, scancode, action, mods)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: key, scancode, action, mods

            character(len=:), pointer :: name

            ! Only printable keys have a name
            name => glfwGetKeyName(key, scancode)
            if (associated(name)) then
                print '(A,'' Key '',I0,'' Scancode '',I0,'' ('',A,'') was '',A,'' with'',A)', header(), key, scancode, &
                    name, action_string(action), mods_string(mods)
            else
                print '(A,'' Key '',I0,'' Scancode '',I0,'' was '',A,'' with'',A)', header(), key, scancode, &
                    action_string(action), mods_string(mods)
            end if
        end subroutine key_callback

        subroutine char_callback(window, codepoint)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: codepoint

            print '(A,'' Character 0x'',Z4.4,'' ('',A,'') input'')', header(), codepoint, utf8(codepoint)
        end subroutine char_callback

        subroutine char_mods_callback(window, codepoint, mods)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: codepoint, mods

            print '(A,'' Character 0x'',Z4.4,'' ('',A,'') with modifiers'',A)', header(), codepoint, &
                utf8(codepoint), mods_string(mods)
        end subroutine char_mods_callback

        subroutine drop_callback(window, paths)
            implicit none
            type(GLFWwindow),                        intent(in) :: window
            character(len=:), dimension(:), pointer, intent(in) :: paths

            integer :: i

            print '(A,'' Drop input: '',I0,'' path(s)'')', header(), size(paths)
            do i = 1, size(paths)
                print '(2X,I0,'': '',A)', i, trim(paths(i))
            end do
        end subroutine drop_callback

        subroutine monitor_callback(monitor, event)
            implicit none
            type(GLFWmonitor),   intent(in) :: monitor
            integer, intent(in) :: event

            if (event == GLFW_CONNECTED) then
                print '(A,'' Monitor connected: '',A)', header(), glfwGetMonitorName(monitor)
            else if (event == GLFW_DISCONNECTED) then
                print '(A,'' Monitor disconnected'')', header()
            end if
        end subroutine monitor_callback

        subroutine joystick_callback(jid, event)
            implicit none
            integer, intent(in) :: jid, event

            if (event == GLFW_CONNECTED) then
                print '(A,'' Joystick '',I0,'' connected: '',A)', header(), jid, glfwGetJoystickName(jid)
            else if (event == GLFW_DISCONNECTED) then
                print '(A,'' Joystick '',I0,'' disconnected'')', header(), jid
            end if
        end subroutine joystick_callback

end program events

