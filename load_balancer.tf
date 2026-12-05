# ==============================================================================
# FICHIER : load_balancer.tf
# ENTRÉE HTTP DE LABSHOP
#
# Rôle : Crée l’ALB public sur deux AZ, son listener et le target group Web avec deux cibles.
# Liens : Le health check /api/health traverse Nginx et vérifie l’API. Cette configuration conserve HTTP/80 ; elle ne crée pas de listener HTTPS ni de WAF.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Point d'entrée public dans les deux subnets dédiés à l'ALB.

# --- aws_lb.labshop ---
# ALB public ; distribue les requêtes vers les cibles saines du target group.
resource "aws_lb" "labshop" {
  name               = "aws-lab-labshop-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]

  subnets = [
    module.application_subnets.subnet_ids["public-alb-a"],
    module.application_subnets.subnet_ids["public-alb-b"],
  ]
}

# L'ALB contacte Nginx sur le port 80.
# Le contrôle de santé vérifie aussi que Nginx peut joindre LabShop.

# --- aws_lb_target_group.web ---
# Groupe de cibles Web ; définit le port et la vérification de santé.
resource "aws_lb_target_group" "web" {
  name        = "aws-lab-web-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = module.application_vpc.vpc_id

  health_check {
    path    = "/api/health"
    matcher = "200"
  }
}

# Terraform enregistre l'EC2 Web par son ID.

# --- aws_lb_target_group_attachment.web ---
# Enregistre une EC2 Web dans le target group existant.
resource "aws_lb_target_group_attachment" "web" {
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.web.id
  port             = 80
}

# Reçoit les requêtes HTTP et les transmet au target group Web.

# --- aws_lb_listener.http ---
# Écoute sur le port configuré puis transmet au target group selon default_action.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.labshop.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}



# Enregistre la seconde EC2 Web dans le target group existant.

# --- aws_lb_target_group_attachment.web_b ---
# Enregistre une EC2 Web dans le target group existant.
resource "aws_lb_target_group_attachment" "web_b" {
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.web_b.id
  port             = 80
}
