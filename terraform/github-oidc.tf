
resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]

  thumbprint_list = [
    "6938fd4d98bab03faadb97b34396831e3780aea1"
  ]

  tags = {
    Name        = "github-actions-oidc"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_iam_role" "shopscale_github_actions_role" {
  name = "shopscale-github-actions-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = aws_iam_openid_connect_provider.github.arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"

      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        }

        StringLike = {
          "token.actions.githubusercontent.com:sub" = "repo:prashantkokate@106525985/Shop-scale@1497359046:ref:refs/heads/*"
        }
      }
    }]
  })

  tags = {
    Name        = "shopscale-github-actions-role"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_iam_role_policy" "shopscale_github_deploy_policy" {
  name = "shopscale-github-deploy-policy"
  role = aws_iam_role.shopscale_github_actions_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
          "ecr:BatchGetImage"
        ]
        Resource = [
          aws_ecr_repository.shopscale_backend.arn,
          aws_ecr_repository.shopscale_frontend.arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ecs:DescribeServices",
          "ecs:DescribeTaskDefinition",
          "ecs:RegisterTaskDefinition",
          "ecs:UpdateService"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = [
          aws_iam_role.shopscale_ecs_execution_role.arn,
          aws_iam_role.shopscale_ecs_task_role.arn
        ]
      }
    ]
  })
}