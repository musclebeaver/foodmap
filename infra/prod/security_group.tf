# EC2 보안 그룹
resource "aws_security_group" "web_sg" {
  name        = "gourmet-map-web-sg"
  description = "Security group for Web Server"
  vpc_id      = aws_vpc.main.id

  # SSH (관리자 접속용)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # ⚠️ 실운영시에는 특정 IP로 제한 권장
  }

  # HTTP (80)
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Spring Boot (8080)
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # 아웃바운드 (전체 허용)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "Gourmet-Map-Web-SG" }
}

# RDS 보안 그룹
resource "aws_security_group" "rds_sg" {
  name        = "gourmet-map-rds-sg"
  description = "Security group for RDS"
  vpc_id      = aws_vpc.main.id

  # EC2 보안 그룹에서의 3306 트래픽만 허용
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  tags = { Name = "Gourmet-Map-RDS-SG" }
}
