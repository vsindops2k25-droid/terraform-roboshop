locals {
    common_name_suffix = "${var.project_name}-${var.environment}"
    catalogue_sg_id = data.aws_ssm_parameter.catalogue_sg_id.value
    private_subnet_id = split("," ,  data.aws_ssm_parameter.private_subnet_ids.value)[0]
    private_subnet_ids = split("," ,  data.aws_ssm_parameter.private_subnet_ids.value)
    ami_id = data.aws_ami.devops-practice.id
    vpc_id = data.aws_ssm_parameter.vpc_id.value 
    backend_lb_listener_arn = data.aws_ssm_parameter.backend_lb_listener_arn.value 
    common_tags = {
        project = var.project_name
        environment = var.environment
        terraform = "true"
    }
     }