! Joystick input test, based on GLFW's tests/joysticks.c
!
! Prints connections and disconnections, and the state of each connected
! joystick (axes, buttons, hats and gamepad state) whenever it changes.
! Close the window to quit.
program joysticks
    use, intrinsic :: iso_c_binding
    use glf90w

    implicit none
    type(GLFWwindow) :: window
    character(len=:), allocatable :: state
    ! Last printed state of each joystick
    character(len=2048), dimension(GLFW_JOYSTICK_1:GLFW_JOYSTICK_LAST) :: last_state = ''
    integer(kind=c_int) :: jid
    integer :: ierr

    call glfwSetErrorCallback(error_callback)

    call glfwInit(ierr)
    if (ierr /= 0) stop 'Error whilst initialising GLFW'

    call glfwSetJoystickCallback(joystick_callback)

    call glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API)
    window = glfwCreateWindow(320, 240, 'Joystick Test')
    if (.not. associated(window)) then
        call glfwTerminate()
        stop 'Error whilst creating window'
    end if

    do jid = GLFW_JOYSTICK_1, GLFW_JOYSTICK_LAST
        if (glfwJoystickPresent(jid)) call print_joystick(jid)
    end do

    do while (.not. glfwWindowShouldClose(window))
        ! Joystick state is polled, not event driven
        call glfwWaitEventsTimeout(0.05_c_double)

        do jid = GLFW_JOYSTICK_1, GLFW_JOYSTICK_LAST
            if (.not. glfwJoystickPresent(jid)) cycle
            state = joystick_state(jid)
            if (state /= last_state(jid)) then
                print '(''Joystick '',I0,'': '',A)', jid, state
                last_state(jid) = state
            end if
        end do
    end do

    call glfwDestroyWindow(window)
    call glfwTerminate()

    contains

        subroutine print_joystick(jid)
            implicit none
            integer(kind=c_int), intent(in) :: jid

            print '(''Joystick '',I0,'': '',A)', jid, glfwGetJoystickName(jid)
            print '(2X,''GUID: '',A)', glfwGetJoystickGUID(jid)
            if (glfwJoystickIsGamepad(jid)) then
                print '(2X,''Gamepad: '',A)', glfwGetGamepadName(jid)
            else
                print '(2X,A)', 'No gamepad mapping'
            end if
        end subroutine print_joystick

        function joystick_state(jid) result(str)
            implicit none
            integer(kind=c_int), intent(in) :: jid
            character(len=:), allocatable   :: str

            real(kind=c_float),          dimension(:), pointer :: axes
            integer(kind=c_signed_char), dimension(:), pointer :: buttons, hats
            type(GLFWgamepadstate) :: gamepad
            integer :: ierr

            axes    => glfwGetJoystickAxes(jid)
            buttons => glfwGetJoystickButtons(jid)
            hats    => glfwGetJoystickHats(jid)

            str = 'axes'
            if (associated(axes)) str = str // axes_string(axes)
            str = str // ' | buttons '
            if (associated(buttons)) str = str // buttons_string(buttons)
            str = str // ' | hats'
            if (associated(hats)) str = str // hats_string(hats)

            if (glfwJoystickIsGamepad(jid)) then
                call glfwGetGamepadState(jid, gamepad, ierr)
                if (ierr == 0) then
                    str = str // ' | gamepad axes' // axes_string(gamepad%axes) &
                              // ' buttons ' // buttons_string(gamepad%buttons)
                end if
            end if
        end function joystick_state

        function axes_string(axes) result(str)
            implicit none
            real(kind=c_float), dimension(:), intent(in) :: axes
            character(len=:), allocatable                :: str

            character(len=8) :: buffer
            integer :: i

            str = ''
            do i = 1, size(axes)
                write(buffer, '(F6.2)') axes(i)
                str = str // ' ' // trim(adjustl(buffer))
            end do
        end function axes_string

        ! One character per button: 1 if pressed, 0 if released
        function buttons_string(buttons) result(str)
            implicit none
            integer(kind=c_signed_char), dimension(:), intent(in) :: buttons
            character(len=:), allocatable                         :: str

            integer :: i

            str = ''
            do i = 1, size(buttons)
                str = str // merge('1', '0', buttons(i) == GLFW_PRESS)
            end do
        end function buttons_string

        ! Direction names of each hat, e.g. "up+right", or "centered"
        function hats_string(hats) result(str)
            implicit none
            integer(kind=c_signed_char), dimension(:), intent(in) :: hats
            character(len=:), allocatable                         :: str

            character(len=:), allocatable :: hat
            integer(kind=c_int) :: val
            integer :: i

            str = ''
            do i = 1, size(hats)
                ! Hat values are bit masks, compare them as c_int
                val = int(hats(i), kind=c_int)
                hat = ''
                if (iand(val, GLFW_HAT_UP)    /= 0) hat = hat // '+up'
                if (iand(val, GLFW_HAT_RIGHT) /= 0) hat = hat // '+right'
                if (iand(val, GLFW_HAT_DOWN)  /= 0) hat = hat // '+down'
                if (iand(val, GLFW_HAT_LEFT)  /= 0) hat = hat // '+left'
                if (len(hat) == 0) then
                    hat = 'centered'
                else
                    hat = hat(2:)
                end if
                str = str // ' ' // hat
            end do
        end function hats_string

        subroutine error_callback(code, desc)
            implicit none
            integer, intent(in) :: code
            character(len=*), intent(in) :: desc

            print '(''Error 0x'',Z0,'': '',A)', code, desc
        end subroutine error_callback

        subroutine joystick_callback(jid, event)
            implicit none
            integer(kind=c_int), intent(in) :: jid, event

            if (event == GLFW_CONNECTED) then
                call print_joystick(jid)
            else if (event == GLFW_DISCONNECTED) then
                print '(''Joystick '',I0,'' disconnected'')', jid
                last_state(jid) = ''
            end if
        end subroutine joystick_callback

end program joysticks
