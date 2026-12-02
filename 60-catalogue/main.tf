resource "aws_instance" "catalogue" {
    ami = data.aws_ami.devops-practice.id
    instance_type = "t3.micro"
    vpc_security_group_ids = [local.catalogue_sg_id]
    subnet_id = local.private_subnet_ids
    tags = merge (
        local.common_tags,
        {
            Name = "${local.common_name_suffix}-catalogue"

        }
    )
} 

# connect the above instance using remote-exec provisioner.
# it will trigger when the catalogue id changed

resource "terraform_data" "catalogue" {
    triggers_replace = [
        aws_instance.catalogue.id
    ]


    connection {
       type = "ssh"
       user = "ec2-user"
       password = "DevOps321"
       host = aws_instance.catalogue.private_ip

    }

    # terraform copies this file to catalogue server

provisioner "file" {
        source = "bootstrap.sh"
        destination = "/tmp/bootstrap.sh"
    }

provisioner "remote-exec" {
        inline = [
            "chmod +x /tmp/bootstrap.sh",
            "sudo sh /tmp/bootstrap.sh catalogue ${var.environment}"
        ]
    }
}



