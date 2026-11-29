! Window icon test (based on GLFW tests/icon.c)
!
! Sets a generated window icon in several sizes.
! User can press:
!   Space   next icon color
!   X       back to the default icon
!   Escape  quit
program icon
    use glf90w

    implicit none
    type(GLFWwindow) :: window
    integer, dimension(3, 5), parameter :: colors = reshape([ &
        255,   0,   0, &  ! red
          0, 255,   0, &  ! green
          0,   0, 255, &  ! blue
        255, 160,   0, &  ! orange
        255, 255, 255  &  ! white
    ], shape(colors))
    integer :: cur_color = 1
    integer :: ierr

    call glfwSetErrorCallback(error_callback)

    call glfwInit(ierr)
    if (ierr /= 0) stop 'Error whilst initialising GLFW'

    call glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API)
    window = glfwCreateWindow(200, 200, 'Window Icon')
    if (.not. associated(window)) then
        call glfwTerminate()
        stop 'Error whilst creating window'
    end if

    call glfwSetKeyCallback(window, key_callback)
    call set_icon(window, colors(:, cur_color))

    do
        call glfwWaitEvents()
        if (glfwWindowShouldClose(window)) exit
    end do

    call glfwDestroyWindow(window)
    call glfwTerminate()

    contains

        ! Disc of the given color on a transparent background, with a
        ! semi-transparent border. Pixels are (RGBA, x, y) unsigned chars
        function make_icon(icon_size, color) result(image)
            implicit none
            integer, intent(in) :: icon_size
            integer, dimension(3), intent(in) :: color
            type(GLFWimage) :: image

            integer, dimension(4, icon_size, icon_size) :: rgba
            real :: r, dx, dy
            integer :: x, y

            r = icon_size / 2.0
            do y = 1, icon_size
                do x = 1, icon_size
                    dx = x - 0.5 - r
                    dy = y - 0.5 - r
                    if (dx*dx + dy*dy <= (0.8*r)**2) then
                        rgba(:, x, y) = [color, 255]
                    else if (dx*dx + dy*dy <= r*r) then
                        rgba(:, x, y) = [color, 128]
                    else
                        rgba(:, x, y) = [0, 0, 0, 0]
                    end if
                end do
            end do

            image = GLFWimage(rgba)
        end function make_icon

        subroutine set_icon(window, color)
            implicit none
            type(GLFWwindow), intent(in) :: window
            integer, dimension(3), intent(in) :: color

            call glfwSetWindowIcon(window, [make_icon(16, color), make_icon(32, color), make_icon(48, color)])
        end subroutine set_icon

        subroutine key_callback(window, key, scancode, action, mods)
            implicit none
            type(GLFWwindow), intent(in) :: window
            integer, intent(in) :: key, scancode, action, mods

            if (action /= GLFW_PRESS) return

            select case (key)
            case (GLFW_KEY_ESCAPE)
                call glfwSetWindowShouldClose(window, .true.)
            case (GLFW_KEY_SPACE)
                cur_color = mod(cur_color, size(colors, 2)) + 1
                call set_icon(window, colors(:, cur_color))
            case (GLFW_KEY_X)
                call glfwSetWindowIcon(window)
            end select
        end subroutine key_callback

        subroutine error_callback(code, desc)
            implicit none
            integer, intent(in) :: code
            character(len=*), intent(in) :: desc

            print '(''Error 0x'',Z0,'': '',A)', code, desc
        end subroutine error_callback

end program icon

