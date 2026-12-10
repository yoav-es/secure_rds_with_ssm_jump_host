"""Draw docs/architecture.png with the official AWS icons.

Run from the repo root (needs Graphviz and `pip install diagrams`):
    python docs/architecture.py
"""

from diagrams import Cluster, Diagram, Edge
from diagrams.aws.compute import EC2
from diagrams.aws.database import RDS
from diagrams.aws.management import SystemsManager
from diagrams.aws.network import InternetGateway, VPCPeering
from diagrams.aws.security import IAMRole, SecretsManager
from diagrams.onprem.client import User

graph = {"pad": "0.4", "nodesep": "0.7", "ranksep": "0.9", "fontsize": "20"}

with Diagram(
    "Secure RDS with an SSM jump host",
    filename="docs/architecture",
    outformat="png",
    show=False,
    direction="LR",
    graph_attr=graph,
):
    user = User("You\n(AWS CLI)")
    ssm = SystemsManager("Systems Manager\nSession Manager")

    with Cluster("AWS region (us-east-1)"):
        secret = SecretsManager("DB password\n(Secrets Manager)")

        with Cluster("Public VPC 10.1.0.0/16"):
            igw = InternetGateway("Internet gateway\n(outbound only)")
            with Cluster("Public subnet 10.1.1.0/24\nSG: no inbound; out 443, 5432"):
                jump = EC2("Jump host\nAmazon Linux 2023")
            role = IAMRole("SSM instance role")

        peering = VPCPeering("VPC peering")

        with Cluster("Private VPC 10.0.0.0/16 (no internet)"):
            with Cluster("Private subnets in 2 AZs\nSG: 5432 from 10.1.1.0/24 only"):
                db = RDS("PostgreSQL\nencrypted, not public")

    user >> Edge(label="start-session /\nport forwarding") >> ssm
    jump >> Edge(label="agent calls out\nHTTPS 443", style="dashed") >> igw >> ssm
    role - Edge(style="dotted") - jump
    jump >> Edge(label="5432") >> peering >> Edge(label="5432") >> db
    db - Edge(style="dotted") - secret
