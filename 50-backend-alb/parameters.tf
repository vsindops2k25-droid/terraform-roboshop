//  The Listener ARN will be given by lb


resource "aws_ssm_parameter" "backend_lb_listener_arn" {
    name = "/${var.project_name}/${var.environment}/backend_lb_listener_arn"
    type = "String"
    value = aws_lb_listener.backend_lb_listener_arn
}  