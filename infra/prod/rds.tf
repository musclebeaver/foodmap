# RDS 인스턴스 (MySQL 8.0)
resource "aws_db_instance" "mysql" {
  identifier             = "gourmet-map-db-prod"
  allocated_storage      = 20
  storage_type           = "gp2"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"

  db_name                = "foodmap"
  username               = "admin"
  password               = "gourmet123!" # ⚠️ 배포 후 변경 권장
  parameter_group_name   = "default.mysql8.0"

  skip_final_snapshot    = true
  publicly_accessible    = false # 외부 접근 차단

  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name

  tags = { Name = "Gourmet-Map-RDS" }
}
