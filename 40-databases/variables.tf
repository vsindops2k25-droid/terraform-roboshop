variable "project_name" {
    default = "roboshop"
}

variable "environment" {
    default = "dev"
}

variable "sg_names" {
    default = [
        # databases
        "monodb", "redis", "rabbitmq", "mysql",
        
        # backend
        "shipping", "cart", "payment", "user", "catalogue", 

        # frontend
        "frontend",

        # bastion
        "bastion",

        # frontend Load Balancer
        "frontend_lb",
        
        # backend Load Balancer
        "backend_lb"

        ]
}

variable "zone_id" {
    default = "Z059775881KDPH1QR4U6"
}

variable "domain_name" {
    default = "aworhwell.shop"
}