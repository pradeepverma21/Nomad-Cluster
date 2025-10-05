job "hello-world" {
  datacenters = ["dev-dc1"]
  type        = "service"

  group "web" {
    count = 1

    network {
      port "http" {
        static = 8080
        to     = 80
      }
    }

    task "nginx" {
      driver = "docker"

      config {
        image = "nginx:alpine"
        ports = ["http"]
        
        volumes = [
          "local:/usr/share/nginx/html"
        ]
      }

      resources {
        cpu    = 100
        memory = 128
      }

      # Create a custom index.html with proper interpolation
      template {
        destination = "local/index.html"
        data        = <<-EOF
<!DOCTYPE html>
<html>
<head>
    <title>Hello from Nomad!</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        .container {
            text-align: center;
            padding: 2rem;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            backdrop-filter: blur(10px);
            box-shadow: 0 8px 32px 0 rgba(31, 38, 135, 0.37);
        }
        h1 {
            font-size: 3rem;
            margin-bottom: 1rem;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        p {
            font-size: 1.2rem;
            margin: 0.5rem 0;
        }
        .success {
            color: #00ff00;
            font-weight: bold;
            font-size: 1.4rem;
            margin: 1.5rem 0;
        }
        .info-box {
            background: rgba(255, 255, 255, 0.2);
            padding: 1rem;
            border-radius: 8px;
            margin-top: 1.5rem;
            text-align: left;
        }
        .label {
            color: #ffd700;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 Hello from Nomad!</h1>
        <p class="success">✅ Your Nomad cluster is working!</p>
        <div class="info-box">
            <p><span class="label">Allocation ID:</span> {{ env "NOMAD_ALLOC_ID" }}</p>
            <p><span class="label">Job Name:</span> {{ env "NOMAD_JOB_NAME" }}</p>
            <p><span class="label">Task:</span> {{ env "NOMAD_TASK_NAME" }}</p>
            <p><span class="label">Node:</span> {{ env "node.unique.name" }}</p>
            <p><span class="label">Datacenter:</span> {{ env "NOMAD_DC" }}</p>
            <p><span class="label">Region:</span> {{ env "NOMAD_REGION" }}</p>
        </div>
    </div>
</body>
</html>
EOF
      }
    }
  }
}