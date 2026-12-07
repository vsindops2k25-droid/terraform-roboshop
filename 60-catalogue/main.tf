resource "aws_instance" "catalogue" {
  ami                    = data.aws_ami.devops-practice.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [local.catalogue_sg_id]
  subnet_id              = local.private_subnet_id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_name_suffix}-catalogue"
    }
  )
}

resource "aws_ec2_instance_state" "catalogue" {
  instance_id = aws_instance.catalogue.id
  state       = "stopped"
  depends_on  = [terraform_data.catalogue]
}

resource "aws_ami_from_instance" "catalogue" {
  name               = "${local.common_name_suffix}-catalogue.ami"
  source_instance_id = aws_instance.catalogue.id
  depends_on         = [aws_ec2_instance_state.catalogue]
}

# connect the above instance using remote-exec provisioner.
# it will trigger when the catalogue id changed
resource "terraform_data" "catalogue" {
  triggers_replace = [
    aws_instance.catalogue.id
  ]

  connection {
    type     = "ssh"            
    user     = "ec2-user"
    password = "DevOps321"
    host     = aws_instance.catalogue.private_ip
  }

  # terraform copies this file to catalogue server
  provisioner "file" {
    source      = "bootstrap.sh"
    destination = "/tmp/bootstrap.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/bootstrap.sh",
      "sudo sh /tmp/bootstrap.sh catalogue ${var.environment}"
    ]
  }
}

resource "aws_lb_target_group" "catalogue" {
  name = "${local.common_name_suffix}-catalogue"
  port = 8080
  protocol = "HTTP"
  vpc_id = local.vpc_id
  dereigration_delay = 60
  health_check {
    healthy_threshold = 2
    interval = 10
    matcher = "200-200"
    path = "/health"
    port = 8080
    protocol = "HTTP"
    timeout = 2
    unhealthy_threshold = 2
  }
}

resource "aws_launch_template" "catalogue" {
  name                                 = "${local.common_name_suffix}-catalogue"
  image_id                             = aws_ami_from_instance.catalogue.id
  instance_initiated_shutdown_behavior = "terminate"
  instance_type                        = "t3.micro"
  update_default_version               = true
  vpc_security_group_ids               = [local.catalogue_sg_id]

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_name_suffix}-catalogue"
    }
  )

  tag_specifications {
    resource_type = "volume"
    tags = merge(
      local.common_tags,
      {
        Name = "${local.common_name_suffix}-catalogue"
      }
    )
  }

  tag_specifications {
    resource_type = "instance"
    tags = merge(
      local.common_tags,
      {
        Name = "${local.common_name_suffix}-catalogue"
      }
    )
  }
}


resource "aws_auto_scaling_group" "catalogue" {
  name = "${local.common_name_suffix}-catalogue"
  max_size = 10
  min_size = 1
  health_check_grace_period = 100
  heath_check_type = "ELB"
  desired_capacity = 1
  force_delete = false
  launch_template {
    id = aws_launch_template.catalogue.id
    version = aws_launch_template.catalogue.latest_version
  }
  vpc_zone_identifier = local.private_subnet_ids
  target_group_arns = [aws_lb_target_group.catalogue.arn]
  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
    triggers = ["launch_template"]
  }

   dynamic "tag" {
    for_each = merge(
      local.common_tags,
      {
        Name = "${local.common_name_suffix}-catalogue"
      }
    )
    content {
      key = tag.key
      value = tag.value 
      propagate_at_launch = true
    }
   }
   timeouts {
    delete = "15m"
   }
}

resource "aws_autoscaling_policy" "catalogue" {
  autoscaling_group_name = aws_auto_scaling_group.catalogue.name
  name = "${local.common_name_suffix}-catalogue"
  policy_type = "TargetTrackingScaling"
  target_tracking_configuration {
    predefined_metric_specfication {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 75.0
  }
}


resource "aws_lb_listener_rule" "catalogue" {
  listener_arn = local.backend_lb_listener_arn
  priority = 10

  action {
    type = "forward"
    target_group_arn = aws_lb_target_group.catalogue.arn

  }

   condition {
      host_header {
         values = ["catalogue.backend-alb-${var.environment}-${var.domain_name}"]

   }
}
}

resource "terraform_data" "catalogue_local" {
  triggers_replace = [
    aws_instance.catalogue_id
  ]

  depends_on = [aws.aws_autoscaling_policy.catalogue]
  provisioner "local-exec" {
    command = "aws ec2 terminate-instances --instance-ids ${aws_instance.catalouge.id}"
  }
}