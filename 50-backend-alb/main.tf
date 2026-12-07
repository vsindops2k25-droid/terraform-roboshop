resource "aws_lb" "backend_lb" {
    name = "${local.common_name_suffix}-backend-lb"
    internal = true
    load_balancer_type = "application"
    security_groups = [local.backend_lb_sg_id]
    subnets =   local.private_subnet_ids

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

resource "aws_route53_record" "backend_alb" {
    zone_id = var.zone_id
    name =  "*.backend-alb-${var.environment}.${var.domain_name}"
    type = "A"
    alias {
        name =  aws.lb.backend_alb.dns_name
        zone_id = aws.lb.backend_alb.zone_id
        evaluate_target_health = true
    }
}


// the below is the manual config.
// this we csn run via laptop. we can run on bastion which are all run as private
// default rule will be there in event listener. after this please refer the screenshot. when anyone hit the url as per the 
// screenshot 
// condition (please refer the screenshot)
// so anyone hit will be redirectd to dev-catalogue
// then click next  and add listenr rule priority : 10
// so you find two listener rules here  (please refer the screenshot)
// refer screenshot: user will hit the url in 21st line then it will hit the load balancer in Route 53 on port 80
// Then it will evaluate the rule cofigured in Listener rule and the Target group.

