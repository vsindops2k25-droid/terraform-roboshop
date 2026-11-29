variable "project_name" {
    default = "roboshop"
}

variable "environment" {
    default = "dev"
}

variable "sg_names" {
    default = [
        # databases
        "mongodb", "redis", "rabbitmq", "mysql",
        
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