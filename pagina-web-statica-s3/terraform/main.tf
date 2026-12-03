# paso 1 elejimos la compañia prestadora del servicio de computacion en la nube

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      }
  }
}

provider "aws" {
  region = "us-east-1" 
}
   
# paso 2 crear el S3

resource "aws_s3_bucket" "staticweb" {
  bucket = "mi-bucket-web-estatica-jairo"

  tags = {
    Name        = "paginaweb"
    Environment = "Dev"
  }
  }

# paso 3. Quitar el bloqueo de acceso público 

resource "aws_s3_bucket_public_access_block" "acceso_publico" {
  bucket = aws_s3_bucket.staticweb.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# paso 4 activar el modo de alojamiento web estático

resource "aws_s3_bucket_website_configuration" "config_web" {
  bucket = aws_s3_bucket.staticweb.id

  index_document {
    suffix = "index.html"
  }
}

# paso 5 crear la política de permisos de mi s3 

resource "aws_s3_bucket_policy" "politica_lectura_publica" {
  bucket = aws_s3_bucket.staticweb.id

  
  depends_on = [aws_s3_bucket_public_access_block.acceso_publico]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.staticweb.arn}/*"
      }
    ]
  })
}

# paso 6 subir index.html y style.css desde la carpeta app/
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.staticweb.id
  key          = "index.html"
  source       = "${path.module}/app/index.html"
  content_type = "text/html"
  etag         = filemd5("${path.module}/app/index.html")
}

resource "aws_s3_object" "style" {
  bucket       = aws_s3_bucket.staticweb.id
  key          = "style.css"
  source       = "${path.module}/app/style.css"
  content_type = "text/css"
  etag         = filemd5("${path.module}/app/style.css")
}

# paso 7 opcional output para ver la URL de tu página al terminar
output "url_sitio_web" {
  value = aws_s3_bucket_website_configuration.config_web.website_endpoint
}