data "aws_ami" "ubuntu" {
  most_recent = true

  owners = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

#==================================================================
# A . Network Layer
#==================================================================

# 1. Creating Custom VPC
resource "aws_vpc" "main" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "main"
  }
}

# 2. Creating 2 Public Subnets within the VPC
resource "aws_subnet" "pub_subnet1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  availability_zone = "us-east-1a"
  tags = {
    Name = "main_pub_subnet1"
  }
}

resource "aws_subnet" "pub_subnet2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true

  availability_zone = "us-east-1b"
  tags = {
    Name = "main_pub_subnet2"
  }
}

# 3. Creating 2 Private Subnets for WebServer within the VPC
resource "aws_subnet" "pri_web_subnet1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.3.0/24"

  availability_zone = "us-east-1a"
  tags = {
    Name = "main_pri_web_subnet1"
  }
}

resource "aws_subnet" "pri_web_subnet2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.4.0/24"

  availability_zone = "us-east-1b"
  tags = {
    Name = "main_pri_web_subnet2"
  }
}

# 4. Creating 2 Private Subnets for DbServer within the VPC
resource "aws_subnet" "pri_Db_Subnet1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.5.0/24"

  availability_zone = "us-east-1a"
  tags = {
    Name = "main_pri_db_subnet1"
  }
}

resource "aws_subnet" "pri_Db_Subnet2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.6.0/24"

  availability_zone = "us-east-1b"
  tags = {
    Name = "main_pri_db_subnet2"
  }
}

# 5. Creating IGW for Inbound and outbound Internet Traffic
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main_igw"
  }
}

# 6. Reserving elastic IP for Nat gateway
resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

# 6 .Creating Nat Gateway for outbound internet connectivity for resources inside private subnet
resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.pub_subnet1.id

  tags = {
    Name = "main_nat_gw"
  }
}

# 7. Creating a Route Table to point internet-bound traffic to the Gateway
resource "aws_route_table" "rt_pub" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0" # Represents all public internet traffic
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "main-pub-route-table"
  }
}

# 8. Creating route table for Outbound internet traffic for resources inside private  subnet
resource "aws_route_table" "rt_pri" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw.id
  }

  tags = {
    Name = "main-pri-route-table"
  }
}

# 9. Creating route table association with public subnets
resource "aws_route_table_association" "pub_subnet_association1" {
  subnet_id      = aws_subnet.pub_subnet1.id
  route_table_id = aws_route_table.rt_pub.id
}
resource "aws_route_table_association" "pub_subnet_association2" {
  subnet_id      = aws_subnet.pub_subnet2.id
  route_table_id = aws_route_table.rt_pub.id
}

# 10. Creating route table association with webserver hosting private subnets
resource "aws_route_table_association" "pri_web_subnet1_association" {
  subnet_id      = aws_subnet.pri_web_subnet1.id
  route_table_id = aws_route_table.rt_pri.id
}

resource "aws_route_table_association" "pri_web_subnet2_association" {
  subnet_id      = aws_subnet.pri_web_subnet2.id
  route_table_id = aws_route_table.rt_pri.id
}

# 11. Creating route table association with dbserver hosting private subnets
resource "aws_route_table_association" "pri_db_subnet1_association" {
  subnet_id      = aws_subnet.pri_Db_Subnet1.id
  route_table_id = aws_route_table.rt_pri.id
}

resource "aws_route_table_association" "pri_db_subnet2_association" {
  subnet_id      = aws_subnet.pri_Db_Subnet2.id
  route_table_id = aws_route_table.rt_pri.id
}


#==================================================================
# B . SECURITY IMPLEMENTED THROUGH SECURITY GROUPS 
#==================================================================
# 1. Public Load Balancer Security Group
resource "aws_security_group" "alb_sg" {
  name        = "alb-security-group"
  description = "Allow incoming HTTP traffic from anywhere"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 2. Private Webserver Security Group
resource "aws_security_group" "ws_sg" {
  name        = "webserver-security-group"
  description = "Allow incoming traffic only from ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 3. Private Dbserver Security Group
resource "aws_security_group" "db_sg" {
  name        = "dbserver-security-group"
  description = "Allow incoming traffic only from Webserver"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ws_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==============================================================================
# C. COMPUTE TIER (Web Servers inside Private App Subnet)
# ==============================================================================

resource "aws_instance" "web_server1" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.pri_web_subnet1.id # Hidden safely in private tier
  vpc_security_group_ids = [aws_security_group.ws_sg.id]

  # Injects the separate userdata.sh template
  user_data = templatefile("${path.module}/userdata.sh", {
    environment_name = "DEV-Tier"
  })

  tags = {
    Name = "${var.instance_name}-1"
  }
}

resource "aws_instance" "web_server2" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.pri_web_subnet2.id # Hidden safely in private tier
  vpc_security_group_ids = [aws_security_group.ws_sg.id]

  # Injects the separate userdata.sh template
  user_data = templatefile("${path.module}/userdata.sh", {
    environment_name = "DEV-Tier"
  })

  tags = {
    Name = "${var.instance_name}-2"
  }
}

# ==============================================================================
# D. DATABASE TIER (Isolated RDS Instances)
# ==============================================================================

resource "aws_db_subnet_group" "db_subnets" {
  name       = "rds-private-subnet-group"
  subnet_ids = [aws_subnet.pri_Db_Subnet1.id, aws_subnet.pri_Db_Subnet2.id]
}

resource "aws_db_instance" "mysql_db" {
  allocated_storage      = 20
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  db_name                = "app_database"
  username               = "admin"
  password               = var.db_password # Configured securely inside variables.tf
  db_subnet_group_name   = aws_db_subnet_group.db_subnets.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  skip_final_snapshot    = true
}

# ==============================================================================
# E. LOAD BALANCER TIER (Public Front End Entry Point)
# ==============================================================================
resource "aws_lb" "external_alb" {
  name               = "public-web-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.pub_subnet1.id, aws_subnet.pub_subnet2.id]
}

# 2. Creating target group
resource "aws_lb_target_group" "alb-tg" {
  name     = "pub-alb-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id


  health_check {
    path                = "/"
    port                = "80"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# 3. Target Group assignment
resource "aws_lb_target_group_attachment" "alb_tg_webserver1_att" {
  target_group_arn = aws_lb_target_group.alb-tg.arn
  target_id        = aws_instance.web_server1.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "alb_tg_webserver2_att" {
  target_group_arn = aws_lb_target_group.alb-tg.arn
  target_id        = aws_instance.web_server2.id
  port             = 80
}

# 4. Creating listener for Load Balancer
resource "aws_lb_listener" "alb_listener" {
  load_balancer_arn = aws_lb.external_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alb-tg.arn
  }
}