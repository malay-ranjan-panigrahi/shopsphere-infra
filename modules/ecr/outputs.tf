output "backend_repository_uri" {
  value = aws_ecrpublic_repository.backend.repository_uri
}

output "frontend_repository_uri" {
  value = aws_ecrpublic_repository.frontend.repository_uri
}
