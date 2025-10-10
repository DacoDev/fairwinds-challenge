# Dale's Fairwinds Interview Challenge

A Django web application designed to be deployed on AWS EKS using Terraform for infrastructure management, and provides easy-to-use scripts to build the infrastructure, deploy the application, and deploy updated Docker image from local to the EKS cluster.

## 🚀 Features

- **Django 5.2** - Python web framework
- **Modern UI** - Responsive design with custom CSS
- **Docker Ready** - Dockerfile provided to build and run site
- **Kubernetes Deployment** - K8s deployment and ingress 
- **Terraform Infrastructure** - AWS EKS cluster provisioning

## 📁 Project Structure

```text
fairwinds-challenge/
├── django-site/           # Django application
│   ├── fairwinds_challenge/
│   │   ├── apps/
│   │   │   └── site/     # Main website app
│   │   ├── static/       # Static files (CSS, JS, images)
│   │   ├── templates/    # HTML templates
│   │   └── settings.py   # Django settings
│   ├── requirements.txt  # Python dependencies
│   ├── Dockerfile        # Container definition
│   └── .dockerignore     # Docker ignore patterns
├── k8s/                  # Kubernetes manifests
│   └── deployment.yaml   # Deployment and Service config
├── terraform/            # Infrastructure as Code
│   ├── main.tf          # Terraform main configuration
│   ├── eks.tf           # EKS cluster setup
│   └── variables.tf     # Variable definitions
├── run.sh               # Development server script
└── README.md            # This file
```

## 🛠️ Prerequisites

### For Local Development

- Python 3.12+
- pip
- virtualenv (optional but recommended)

### For Docker

- Docker Desktop or Docker Engine
- Docker Compose (optional)

### For Kubernetes

- kubectl
- Access to a Kubernetes cluster or Minikube/Kind for local testing

### For AWS Deployment

- Terraform 1.0+
- AWS CLI configured with appropriate credentials
- AWS account with EKS permissions

## 🏃 Running the Django site locally

### Option 1: Local Development (Easiest)

1. **Clone the repository:**

   ```bash
   git clone <repository-url>
   cd fairwinds-challenge/django-site
   ```

2. **Run the development server:**

   ```bash
   ./run-local-django.sh
   ```

   This script will:
   - Create a virtual environment
   - Install dependencies
   - Run database migrations
   - Collect static files
   - Start the Django development server

3. **Access the application:**
   Open your browser and navigate to `http://127.0.0.1:8000`

### Option 2: Manual Setup

1. **Navigate to the Django directory:**
   ```bash
   cd django-site/fairwinds_challenge
   ```

2. **Create and activate virtual environment:**
   ```bash
   python3 -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r ../requirements.txt
   ```

4. **Run migrations:**
   ```bash
   python manage.py migrate
   ```

5. **Collect static files:**
   ```bash
   python manage.py collectstatic --noinput
   ```

6. **Create a superuser (optional):**
   ```bash
   python manage.py createsuperuser
   ```

7. **Start the development server:**
   ```bash
   python manage.py runserver
   ```

### Option 3: Docker

1. **Build the Docker image:**
   ```bash
   cd django-site
   docker build -t fairwinds-challenge:latest .
   ```

2. **Run the container:**
   ```bash
   docker run -p 8000:8000 fairwinds-challenge:latest
   ```

3. **Access the application:**
   Navigate to `http://localhost:8000`

### Option 4: Kubernetes (Local)

1. **Build and load the image (for Minikube/Kind):**
   ```bash
   cd django-site
   docker build -t fairwinds-challenge:latest .
   
   # For Minikube
   minikube image load fairwinds-challenge:latest
   
   # For Kind
   kind load docker-image fairwinds-challenge:latest
   ```

2. **Apply Kubernetes manifests:**
   ```bash
   kubectl apply -f k8s/deployment.yaml
   ```

3. **Check the deployment:**
   ```bash
   kubectl get deployments
   kubectl get pods
   kubectl get services
   ```

4. **Access the application:**
   ```bash
   # For Minikube
   minikube service fairwinds-challenge-service
   
   # For Kind/other clusters
   kubectl port-forward service/fairwinds-challenge-service 8000:80
   ```

## ☁️ AWS Deployment with Terraform

### Prerequisites

- AWS CLI configured: `aws configure`
- Terraform installed
- Appropriate AWS IAM permissions

### Steps

1. **Navigate to Terraform directory:**

   ```bash
   cd terraform
   ```

2. **Initialize Terraform:**

   ```bash
   terraform init
   ```

3. **Review the plan:**

   ```bash
   terraform plan
   ```

4. **Apply the configuration:**

   ```bash
   terraform apply
   ```

5. **Get EKS cluster credentials:**

   ```bash
   aws eks update-kubeconfig --name <cluster-name> --region us-east-1
   ```

6. **Build and push Docker image to ECR:**

   ```bash
   # Create ECR repository
   aws ecr create-repository --repository-name fairwinds-challenge
   
   # Login to ECR
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
   
   # Build and tag
   cd ../django-site
   docker build -t fairwinds-challenge:latest .
   docker tag fairwinds-challenge:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/fairwinds-challenge:latest
   
   # Push
   docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/fairwinds-challenge:latest
   ```

7. **Update deployment.yaml with ECR image URL and deploy:**

   ```bash
   kubectl apply -f ../k8s/deployment.yaml
   ```

8. **Get the LoadBalancer URL:**

   ```bash
   kubectl get service fairwinds-challenge-service
   ```

## 📝 Application Pages

- **Home Page** (`/`) - Welcome page with feature cards
- **About Page** (`/about/`) - Information about the project
- **Admin Panel** (`/admin/`) - Django admin interface (requires superuser)

## 🔧 Configuration

### Environment Variables

For production deployment, set these environment variables:

- `DEBUG` - Set to `False` for production
- `SECRET_KEY` - Django secret key (generate a new one for production)
- `ALLOWED_HOSTS` - Comma-separated list of allowed hosts
- `DATABASE_URL` - Database connection string (optional)

### Production Settings

For production deployment, consider:

1. **Update `settings.py`:**
   - Use environment variables for sensitive data
   - Configure production database (PostgreSQL recommended)
   - Set up proper static/media file storage
   - Enable security settings (CSRF, HTTPS, etc.)

2. **Use a production database:**
   - PostgreSQL, MySQL, or managed database service
   - Update `DATABASES` setting in `settings.py`

3. **Configure static files:**
   - Use WhiteNoise (included) or CDN
   - Set up S3 for media files

4. **Security checklist:**

   ```bash
   python manage.py check --deploy
   ```

## 🧪 Testing

Run the Django test suite:

```bash
cd django-site/fairwinds_challenge
python manage.py test
```

## 📚 Technology Stack

- **Backend Framework:** Django 5.2.7
- **WSGI Server:** Gunicorn 23.0.0
- **Static Files:** WhiteNoise 6.8.2
- **Container:** Docker
- **Orchestration:** Kubernetes
- **Infrastructure:** Terraform, AWS EKS
- **Frontend:** HTML5, CSS3 (Vanilla CSS)
