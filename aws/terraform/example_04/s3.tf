module "s3_bucket" {
  source        = "./modules/s3"
  bucket        = var.s3_bucket_name
  force_destroy = false
  versioning    = true
  tags = {
    Environment = "example_04"
    Name        = var.s3_bucket_name
  }
}
