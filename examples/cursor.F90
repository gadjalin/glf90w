! Cursor and input mode test (based on GLFW tests/cursor.c)
!
! User can press:
!   1-9, 0  standard cursors (arrow, ibeam, crosshair, pointing hand,
!           resize EW, NS, NWSE, NESW, all, not allowed)
!   C       custom image cursor
!   D       default cursor
!   N       normal cursor mode
!   H       hidden cursor mode
!   S       disabled cursor mode (cursor is locked and hidden)
!   X       captured cursor mode (cursor is confined to the window)
!   R       toggle raw mouse motion (in disabled mode, if supported)
!   P       toggle printing the cursor position
!   Escape  back to normal mode, or quit
program cursor
    use, intrinsic :: iso_fortran_env
    use glf90w

    implicit none
    type(GLFWwindow) :: window
    integer, dimension(10), parameter :: shapes = [ &
        GLFW_ARROW_CURSOR, GLFW_IBEAM_CURSOR, GLFW_CROSSHAIR_CURSOR, GLFW_POINTING_HAND_CURSOR, &
        GLFW_RESIZE_EW_CURSOR, GLFW_RESIZE_NS_CURSOR, GLFW_RESIZE_NWSE_CURSOR, &
        GLFW_RESIZE_NESW_CURSOR, GLFW_RESIZE_ALL_CURSOR, GLFW_NOT_ALLOWED_CURSOR]
    character(len=13), dimension(10), parameter :: shape_names = [character(len=13) :: &
        'arrow', 'ibeam', 'crosshair', 'pointing hand', 'resize EW', 'resize NS', &
        'resize NWSE', 'resize NESW', 'resize all', 'not allowed']
    type(GLFWcursor), dimension(10) :: standard_cursors
    type(GLFWcursor) :: custom_cursor
    logical :: print_position = .false.
    integer :: ierr, i

    call glfwSetErrorCallback(error_callback)

    call glfwInit(ierr)
    if (ierr /= 0) stop 'Error whilst initialising GLFW'

    do i = 1, size(shapes)
        standard_cursors(i) = glfwCreateStandardCursor(shapes(i))
    end do
    custom_cursor = glfwCreateCursor(make_cursor_image(32), 16, 16)

    call glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API)
    window = glfwCreateWindow(640, 480, 'Cursor Test')
    if (.not. associated(window)) then
        call glfwTerminate()
        stop 'Error whilst creating window'
    end if

    call glfwSetKeyCallback(window, key_callback)
    call glfwSetCursorPosCallback(window, cursor_position_callback)

    do
        call glfwWaitEvents()
        if (glfwWindowShouldClose(window)) exit
    end do

    call glfwDestroyWindow(window)
    do i = 1, size(standard_cursors)
        if (associated(standard_cursors(i))) call glfwDestroyCursor(standard_cursors(i))
    end do
    if (associated(custom_cursor)) call glfwDestroyCursor(custom_cursor)
    call glfwTerminate()

    contains

        ! Red cross on a transparent background, hotspot at the center
        function make_cursor_image(cursor_size) result(image)
            implicit none
            integer, intent(in) :: cursor_size
            type(GLFWimage)     :: image

            integer, dimension(4, cursor_size, cursor_size) :: rgba
            integer :: x, y, half

            half = cursor_size / 2
            do y = 1, cursor_size
                do x = 1, cursor_size
                    if (abs(x - half) <= 1 .or. abs(y - half) <= 1) then
                        rgba(:, x, y) = [255, 0, 0, 255]
                    else
                        rgba(:, x, y) = [0, 0, 0, 0]
                    end if
                end do
            end do

            image = GLFWimage(rgba)
        end function make_cursor_image

        subroutine set_mode(window, mode, name)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: mode
            character(len=*),    intent(in) :: name

            call glfwSetInputMode(window, GLFW_CURSOR, mode)
            print '(''Cursor mode: '',A)', name
        end subroutine set_mode

        subroutine key_callback(window, key, scancode, action, mods)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: key, scancode, action, mods

            integer :: n

            if (action /= GLFW_PRESS) return

            select case (key)
            case (GLFW_KEY_1:GLFW_KEY_9, GLFW_KEY_0)
                n = merge(10, key - GLFW_KEY_1 + 1, key == GLFW_KEY_0)
                call glfwSetCursor(window, standard_cursors(n))
                print '(''Standard cursor: '',A)', trim(shape_names(n))
            case (GLFW_KEY_C)
                call glfwSetCursor(window, custom_cursor)
                print '(A)', 'Custom cursor'
            case (GLFW_KEY_D)
                call glfwSetCursor(window)
                print '(A)', 'Default cursor'
            case (GLFW_KEY_N)
                call set_mode(window, GLFW_CURSOR_NORMAL, 'normal')
            case (GLFW_KEY_H)
                call set_mode(window, GLFW_CURSOR_HIDDEN, 'hidden')
            case (GLFW_KEY_S)
                call set_mode(window, GLFW_CURSOR_DISABLED, 'disabled')
            case (GLFW_KEY_X)
                call set_mode(window, GLFW_CURSOR_CAPTURED, 'captured')
            case (GLFW_KEY_R)
                if (glfwRawMouseMotionSupported()) then
                    call glfwSetInputMode(window, GLFW_RAW_MOUSE_MOTION, &
                        merge(GLFW_FALSE, GLFW_TRUE, glfwGetInputMode(window, GLFW_RAW_MOUSE_MOTION) == GLFW_TRUE))
                    print '(''Raw mouse motion: '',L1)', glfwGetInputMode(window, GLFW_RAW_MOUSE_MOTION) == GLFW_TRUE
                else
                    print '(A)', 'Raw mouse motion is not supported'
                end if
            case (GLFW_KEY_P)
                print_position = .not. print_position
            case (GLFW_KEY_ESCAPE)
                if (glfwGetInputMode(window, GLFW_CURSOR) /= GLFW_CURSOR_NORMAL) then
                    call set_mode(window, GLFW_CURSOR_NORMAL, 'normal')
                else
                    call glfwSetWindowShouldClose(window, .true.)
                end if
            end select
        end subroutine key_callback

        subroutine cursor_position_callback(window, x, y)
            implicit none
            type(GLFWwindow), intent(in) :: window
            real(kind=real64), intent(in) :: x, y

            if (print_position) print '(''Cursor position: '',F0.3,'' '',F0.3)', x, y
        end subroutine cursor_position_callback

        subroutine error_callback(code, desc)
            implicit none
            integer, intent(in) :: code
            character(len=*), intent(in) :: desc

            print '(''Error 0x'',Z0,'': '',A)', code, desc
        end subroutine error_callback

end program cursor

