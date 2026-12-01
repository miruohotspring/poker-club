output "nextauth_table_name" {
  value = aws_dynamodb_table.next_auth.name
}

output "dynamodb_access_role_arn" {
  value = aws_iam_role.nextauth_dynamodb_role.arn
}
