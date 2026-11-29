resource "aws_lb" "backend_lb" {
    name = "${local.common_name_suffix}-backend-lb"
    internal = true
    load_balancer_type = "application"
    security_groups = [local.backend_lb_sg_id]
    subnets =   local.public_subnet_ids

    enable_deletion_protection = false   # prevents accidental deletion from UI

     
     tags = merge (
        local.common_tags,
        {
            Name = "${local.common_name_suffix}-backend_lb"
        }
    )
}


resource "aws_lb_listener" "backend_end" {
    load_balancer_arn = aws_lb.backend_lb.arn
    port = "80"
    protocol = "HTTP"

    default_action {
        type = "fixed-response"

        fixed_response {
            content_type = "text/plain"
            message_body = "Hi, I'm from backend LB" 
            status_code = "200"
        }
    }

}