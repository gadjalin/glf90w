! Gamma correction test (based on GLFW tests/gamma.c)
!
! Changes the gamma ramp of the primary monitor.
! User can press:
!   Up/Down  increase/decrease gamma (glfwSetGamma)
!   I        invert the red channel of the current ramp (GLFWgammaramp)
!   R        restore the original ramp
!   Escape   quit
program gamma
    use glf90w

    implicit none
    type(GLFWwindow)    :: window
    type(GLFWmonitor)   :: monitor
    type(GLFWgammaramp) :: original
    real  :: gamma_value = 1.0
    integer :: ierr

    call glfwSetErrorCallback(error_callback)

    call glfwInit(ierr)
    if (ierr /= 0) stop 'Error whilst initialising GLFW'

    monitor = glfwGetPrimaryMonitor()
    original = glfwGetGammaRamp(monitor)
    if (.not. allocated(original%red)) then
        call glfwTerminate()
        stop 'Gamma ramps are not available'
    end if
    print '(''Monitor '',A,'', gamma ramp size '',I0)', glfwGetMonitorName(monitor), size(original%red)

    call glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API)
    window = glfwCreateWindow(320, 240, 'Gamma Test')
    if (.not. associated(window)) then
        call glfwTerminate()
        stop 'Error whilst creating window'
    end if

    call glfwSetKeyCallback(window, key_callback)

    do
        call glfwWaitEvents()
        if (glfwWindowShouldClose(window)) exit
    end do

    call glfwSetGammaRamp(monitor, original)
    call glfwDestroyWindow(window)
    call glfwTerminate()

    contains

        subroutine set_gamma(val)
            implicit none
            real, intent(in) :: val

            gamma_value = max(0.1, val)
            call glfwSetGamma(monitor, gamma_value)
            print '(''Gamma: '',F0.1)', gamma_value
        end subroutine set_gamma

        subroutine invert_red()
            implicit none
            type(GLFWgammaramp) :: ramp

            ! Values are in 0..65535
            ramp = glfwGetGammaRamp(monitor)
            if (.not. allocated(ramp%red)) return
            ramp%red = 65535 - ramp%red
            call glfwSetGammaRamp(monitor, ramp)
            print '(A)', 'Red channel inverted'
        end subroutine invert_red

        subroutine key_callback(window, key, scancode, action, mods)
            implicit none
            type(GLFWwindow),    intent(in) :: window
            integer, intent(in) :: key, scancode, action, mods

            if (action == GLFW_RELEASE) return

            select case (key)
            case (GLFW_KEY_ESCAPE)
                call glfwSetWindowShouldClose(window, .true.)
            case (GLFW_KEY_UP)
                call set_gamma(gamma_value + 0.1)
            case (GLFW_KEY_DOWN)
                call set_gamma(gamma_value - 0.1)
            case (GLFW_KEY_I)
                if (action == GLFW_PRESS) call invert_red()
            case (GLFW_KEY_R)
                if (action == GLFW_PRESS) then
                    call glfwSetGammaRamp(monitor, original)
                    gamma_value = 1.0
                    print '(A)', 'Original ramp restored'
                end if
            end select
        end subroutine key_callback

        subroutine error_callback(code, desc)
            implicit none
            integer, intent(in) :: code
            character(len=*), intent(in) :: desc

            print '(''Error 0x'',Z0,'': '',A)', code, desc
        end subroutine error_callback

end program gamma

