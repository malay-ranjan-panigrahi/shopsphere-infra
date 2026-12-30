# Create the IAM policy required by AWS Load Balancer Controller.
resource "aws_iam_policy" "load_balancer_controller" {
  name        = "shopsphere-dev-aws-load-balancer-controller"
  description = "Permissions for AWS Load Balancer Controller"

  # Load the official policy downloaded from the controller repository.
  policy = file("${path.module}/aws-load-balancer-controller-policy.json")
}

# Define the trust relationship between EKS OIDC and the controller service account.
data "aws_iam_policy_document" "load_balancer_controller_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.eks.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.eks.url, "https://", "")}:sub"
      values   = ["system:serviceaccount:kube-system:aws-load-balancer-controller"]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.eks.url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

# Create a dedicated IAM role for the controller.
resource "aws_iam_role" "load_balancer_controller" {
  name               = "shopsphere-dev-aws-load-balancer-controller"
  assume_role_policy = data.aws_iam_policy_document.load_balancer_controller_assume_role.json
}

# Attach the required permissions to the dedicated role.
resource "aws_iam_role_policy_attachment" "load_balancer_controller" {
  role       = aws_iam_role.load_balancer_controller.name
  policy_arn = aws_iam_policy.load_balancer_controller.arn
}
