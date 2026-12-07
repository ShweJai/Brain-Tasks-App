output "ecr_repository_url" {
  value = aws_ecr_repository.app.repository_url
}

output "github_connection_arn" {
  description = "Approve this connection once in the console before the first pipeline run"
  value       = aws_codeconnections_connection.github.arn
}

output "pipeline_name" {
  value = aws_codepipeline.app.name
}

output "codebuild_log_group" {
  value = aws_cloudwatch_log_group.codebuild.name
}
