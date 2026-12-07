resource "aws_lb" "frontend_lb" {
    name = "${local.common_name_suffix}-frontend-lb"
    internal = false
    load_balancer_type = "application"
    security_groups = [local.frontend_lb_sg_id]
    subnets =   local.public_subnet_ids

    enable_deletion_protection = false   # prevents accidental deletion from UI

     
     tags = merge (
        local.common_tags,
        {
            Name = "${local.common_name_suffix}-frontend_lb"
        }
    )
}

resource "aws_lb_listener" "frontend_lb" {
    load_balancer_arn = aws_lb.frontend_lb.arn
    port = "443"
    protocol = "HTTPS"
    ssl_policy = "ELBSecurityPolicy-TLS13-1-3-2001-06"
    certificate_arn = local.frontend_lb_certificate_arn 
    default_action {
        type = "fixed-response"

        fixed_response {
            content_type = "text/plain"
            message_body = "<h1>Hi, I'm from HTTPS frontend LB</h1>" 
            status_code = "200"
        }
    }
    
}

resource "aws_route53_record" "frontend_alb" {
    zone_id = var.zone_id
    name =  "roboshop-${var.environment}.${var.domain_name}"
    type = "A"
    allow_overwrite = true
    alias {
        name =  aws.lb.frontend_alb.dns_name
        zone_id = aws.lb.frontend_alb.zone_id
        evaluate_target_health = true
    }
}



