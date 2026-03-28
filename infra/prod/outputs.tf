# VPC 기본 정보
output "vpc_id" {
  value = aws_vpc.main.id
}

# EC2 접속 정보
output "app_server_public_ip" {
  value = aws_instance.app_server.public_ip
}

# RDS 접속 정보
output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}

# S3 버킷 정보
output "s3_bucket_name" {
  value = aws_s3_bucket.image_bucket.id
}

# CloudFront 도메인 (이미지 접근 URL)
output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.cdn.domain_name
}
