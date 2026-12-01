# Vercel Functions が長期アクセスキーなしで DynamoDB に接続するためのロール。
# OIDC provider は k8s-home の infra/terraform/vercel-oidc で管理している。
locals {
  vercel_team    = "miruohotsprings-projects"
  vercel_project = "poker-club"
}

data "aws_iam_openid_connect_provider" "vercel" {
  url = "https://oidc.vercel.com/${local.vercel_team}"
}

resource "aws_iam_role" "vercel" {
  name = "poker-club-vercel"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = data.aws_iam_openid_connect_provider.vercel.arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "oidc.vercel.com/${local.vercel_team}:aud" = "https://vercel.com/${local.vercel_team}"
        }
        StringLike = {
          # これまでのアクセスキーと同じく production / preview / development すべてで使う
          "oidc.vercel.com/${local.vercel_team}:sub" = "owner:${local.vercel_team}:project:${local.vercel_project}:environment:*"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "vercel" {
  role       = aws_iam_role.vercel.name
  policy_arn = aws_iam_policy.nextauth_dynamodb_policy.arn
}

output "vercel_role_arn" {
  value = aws_iam_role.vercel.arn
}
