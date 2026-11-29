! Simple GLF90W program to open a new window.
!
! Close the window or press Escape to stop
!
! GLFW errors are caught and printed by the error callback
program simple_window
    use glf90w

    implicit none
    type(GLFWwindow) :: window
    integer :: ierr

    call glfwSetErrorCallback(error_callback)

    call glfwInit(ierr)
    if (ierr /= 0) stop 'Error whilst initialising GLFW'

    window = glfwCreateWindow(800, 600, 'Hello World')
    if (.not. associated(window)) then
        call glfwTerminate()
        stop 'Error whilst creating window'
    end if

    call glfwSetKeyCallback(window, key_callback)
    call glfwMakeContextCurrent(window)

    do
        call glfwPollEvents()

        call glfwSwapBuffers(window)
        if (glfwWindowShouldClose(window)) exit
    end do

    call glfwDestroyWindow(window)
    call glfwTerminate()

    contains

        subroutine key_callback(window, key, scancode, action, mods)
            implicit none
            type(GLFWwindow), intent(in) :: window
            integer, intent(in) :: key, scancode, action, mods

            if (action /= GLFW_PRESS) return

            select case (key)
            case (GLFW_KEY_ESCAPE)
                call glfwSetWindowShouldClose(window, .true.)
            end select
        end subroutine key_callback

        subroutine error_callback(code, desc)
            implicit none
            integer, intent(in) :: code
            character(len=*), intent(in) :: desc

            print '(''Error 0x'',Z0,'': '',A)', code, desc
        end subroutine error_callback

end program simple_window
