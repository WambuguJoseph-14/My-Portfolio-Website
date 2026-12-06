import { Fragment, useState, useEffect, useRef } from "react";
import { motion } from "motion/react";
import {
  Sun, Moon, Menu, X, Github, Linkedin, MessageCircle,
  Mail, Phone, Download, ExternalLink, Terminal,
  Cloud, Bot, Headphones, GitBranch, Activity,
  MapPin, Calendar, Send, ChevronRight, Award,
  CheckCircle2, Zap, Users, Shield, Globe, Server,
  ArrowRight, RefreshCw,
} from "lucide-react";

type Page = "home" | "about" | "skills" | "projects" | "resume" | "contact";

const RESUME_URL = "/Joseph_Wambugu_Resume.pdf";
const RESUME_FILENAME = "Joseph_Wambugu_Resume.pdf";

// ── DATA ────────────────────────────────────────────────────────────────────

const ROLES = [
  "DevOps Engineer",
  "AI Automation Engineer",
  "Cloud Engineer",
  "IT Support Specialist",
  "Customer Service Specialist",
];

const CLOUDS = ["AWS", "Azure", "GCP", "Oracle OCI"];

const STATS = [
  { value: "7+", label: "Years Experience" },
  { value: "100+", label: "Users Supported" },
  { value: "99%", label: "System Uptime" },
  { value: "35%", label: "Connectivity Improved" },
];

// Single critical path: Intake → Automate → Deliver → Operate.
// Each stage is a boundary; the edge label names the hand-off.
const WORKFLOW_STAGES = [
  {
    label: "Intake",
    icon: Headphones,
    nodes: [
      { title: "Requests", desc: "Email · chat · phone" },
      { title: "Unified queue", desc: "Jira Service Management" },
    ],
    edge: "classify",
  },
  {
    label: "Automate",
    icon: Bot,
    nodes: [
      { title: "AI triage", desc: "OpenAI · prompt routing" },
      { title: "Workflow", desc: "n8n · Zapier · Make" },
    ],
    edge: "provision",
  },
  {
    label: "Deliver",
    icon: GitBranch,
    nodes: [
      { title: "Infrastructure", desc: "Terraform · Ansible" },
      { title: "Build & runtime", desc: "Docker · Kubernetes" },
    ],
    edge: "observe",
  },
  {
    label: "Operate",
    icon: Activity,
    nodes: [
      { title: "Monitoring", desc: "Prometheus · Grafana · ELK" },
      { title: "Feedback", desc: "SLO reviews · runbooks" },
    ],
    edge: "",
  },
];

const SKILL_CATEGORIES = [
  {
    name: "Cloud Platforms",
    icon: Cloud,
    accent: "text-blue-600 dark:text-blue-400",
    bg: "bg-blue-50 dark:bg-blue-950/30",
    border: "border-blue-200 dark:border-blue-800",
    skills: [
      { name: "AWS (EC2, S3, Lambda, IAM, CloudWatch)", desc: "Core compute, storage, serverless, and monitoring on Amazon Web Services" },
      { name: "Microsoft Azure", desc: "Azure VMs, App Services, Azure AD, AKS, Logic Apps, and DevOps pipelines" },
      { name: "Google Cloud Platform (GCP)", desc: "Compute Engine, Cloud Storage, Cloud Functions, Pub/Sub, and IAM basics" },
      { name: "Oracle Cloud Infrastructure (OCI)", desc: "OCI Compute, VCN, Object Storage, IAM policies, and Load Balancers" },
      { name: "Multi-Cloud Architecture", desc: "Designing and deploying resilient infrastructure across AWS, Azure, GCP, and OCI simultaneously" },
    ],
  },
  {
    name: "DevOps & CI/CD",
    icon: GitBranch,
    accent: "text-orange-600 dark:text-orange-400",
    bg: "bg-orange-50 dark:bg-orange-950/30",
    border: "border-orange-200 dark:border-orange-800",
    skills: [
      { name: "GitHub Actions / Jenkins / GitLab CI", desc: "End to end pipeline automation for build, test, and deployment workflows" },
      { name: "Docker", desc: "Application containerization for consistent, portable environments across all stages" },
      { name: "Kubernetes (EKS, AKS, GKE, OKE)", desc: "Container orchestration enabling auto-scaling and self healing deployments" },
      { name: "Terraform", desc: "Infrastructure as Code for declarative, version-controlled multi cloud provisioning" },
      { name: "Ansible", desc: "Agentless configuration management and automated server provisioning" },
      { name: "ArgoCD / GitOps (Helm, Kustomize)", desc: "Declarative, git driven continuous delivery for Kubernetes environments" },
    ],
  },
  {
    name: "AI & Automation",
    icon: Bot,
    accent: "text-purple-600 dark:text-purple-400",
    bg: "bg-purple-50 dark:bg-purple-950/30",
    border: "border-purple-200 dark:border-purple-800",
    skills: [
      { name: "n8n (Workflow Automation)", desc: "Open source tool for building complex multi step business process automations" },
      { name: "Zapier & Make (Integromat)", desc: "No-code/low-code platforms connecting hundreds of SaaS tools and services" },
      { name: "OpenAI API / LLM Integration", desc: "Building AI powered chatbots, document processors, and intelligent workflows" },
      { name: "Python (FastAPI, scripting)", desc: "Automation scripts, REST APIs, and AI integration for business workflows" },
      { name: "Prompt Engineering", desc: "Designing effective prompts for enterprise AI workflows, ticket routing, and chatbots" },
      { name: "AI Ticket Classification & Routing", desc: "Intelligent helpdesk automation that reduces manual ticket handling significantly" },
    ],
  },
  {
    name: "IT Support (L1 and L2)",
    icon: Headphones,
    accent: "text-green-600 dark:text-green-400",
    bg: "bg-green-50 dark:bg-green-950/30",
    border: "border-green-200 dark:border-green-800",
    skills: [
      { name: "Jira Service Management", desc: "ITSM ticketing, incident tracking, SLA monitoring, and escalation workflow design" },
      { name: "Active Directory & Group Policy", desc: "User provisioning, access control enforcement, and directory services management" },
      { name: "Microsoft 365 Administration", desc: "Exchange, Teams, SharePoint, OneDrive, licensing, and tenant administration" },
      { name: "Windows Server & Linux OS", desc: "Server administration, performance monitoring, patch management, and troubleshooting" },
      { name: "Remote Desktop & VPN Support", desc: "Virtual diagnostics and system configuration for distributed remote teams" },
      { name: "Endpoint Security & Antivirus", desc: "Deploying endpoint protection, backup strategies, and security compliance" },
    ],
  },
  {
    name: "CRM & SaaS Tools",
    icon: Users,
    accent: "text-cyan-600 dark:text-cyan-400",
    bg: "bg-cyan-50 dark:bg-cyan-950/30",
    border: "border-cyan-200 dark:border-cyan-800",
    skills: [
      { name: "HubSpot CRM", desc: "Contact management, support ticket automation, and customer lifecycle workflows" },
      { name: "Zoho CRM", desc: "Contact management, support ticket automation, and customer lifecycle workflows" },
      { name: "Salesforce (basics)", desc: "Case management, lead tracking, and basic CRM workflow configuration" },
      { name: "Google Workspace", desc: "Full administration of Gmail, Drive, Meet, Calendar, and Workspace security" },
      { name: "Microsoft 365 / Office Suite", desc: "Enterprise productivity, collaboration tools, and tenant administration" },
    ],
  },
  {
    name: "Monitoring & Observability",
    icon: Activity,
    accent: "text-yellow-600 dark:text-yellow-400",
    bg: "bg-yellow-50 dark:bg-yellow-950/30",
    border: "border-yellow-200 dark:border-yellow-800",
    skills: [
      { name: "Prometheus & Grafana", desc: "Metrics collection, alerting, and visualization dashboards for system health" },
      { name: "ELK Stack (Elasticsearch, Logstash, Kibana)", desc: "Centralized log aggregation, search, and interactive analysis across distributed systems" },
      { name: "Datadog / Dynatrace (basics)", desc: "APM and full-stack infrastructure monitoring for cloud-native applications" },
      { name: "CloudWatch / OCI Logging", desc: "Cloud-native monitoring, alerting rules, and log management on AWS and OCI" },
      { name: "OpenTelemetry", desc: "Vendor-neutral distributed tracing and observability pipeline instrumentation" },
    ],
  },
  {
    name: "Networking & Security",
    icon: Shield,
    accent: "text-red-600 dark:text-red-400",
    bg: "bg-red-50 dark:bg-red-950/30",
    border: "border-red-200 dark:border-red-800",
    skills: [
      { name: "VPN & Network Configuration", desc: "Setting up and troubleshooting VPN connections for secure remote access" },
      { name: "IAM / RBAC (AWS, Azure, OCI)", desc: "Identity and access management policies and role-based access control enforcement" },
      { name: "pfSense Firewall", desc: "Open-source firewall and router management for network perimeter security" },
      { name: "DNS, HTTP/S, TCP/IP Networking", desc: "Core protocols for diagnosing and resolving complex connectivity issues" },
      { name: "ITIL v4 Framework", desc: "Service management best practices for incident, problem, change, and asset management" },
    ],
  },
];

const SOFT_SKILLS = [
  { name: "Technical Communication", desc: "Translating complex IT concepts into clear, accessible language for all audiences" },
  { name: "Customer Empathy", desc: "Understanding user pain points and delivering support with patience and professionalism" },
  { name: "Problem-Solving", desc: "Structured, analytical approach to diagnosing and resolving technical and operational issues" },
  { name: "Remote Collaboration", desc: "Effective communication and delivery across distributed, multi-timezone global teams" },
  { name: "Time Management", desc: "Prioritizing workloads to consistently meet SLAs and delivery deadlines under pressure" },
  { name: "Documentation & Knowledge Sharing", desc: "Creating clear runbooks, SOPs, and knowledge-base articles for teams and end-users" },
  { name: "Continuous Learning", desc: "Actively pursuing certifications and staying current with cloud, DevOps, and AI trends" },
  { name: "Cross-Functional Collaboration", desc: "Working effectively across engineering, operations, and business stakeholder groups" },
];

const PROJECTS = [
  {
    id: 1,
    category: "DevOps",
    categoryColor: "text-orange-700 dark:text-orange-300 bg-orange-100 dark:bg-orange-950/60",
    title: "CI/CD Pipeline Automation for Microservices Application",
    description: "Fully automated CI/CD pipeline for a multi-service application enabling teams to ship with speed and confidence.",
    bullets: [
      "Built Jenkins and GitHub Actions pipelines covering build, test, security scan, and deployment stages",
      "Containerized 8 microservices with Docker and deployed to Kubernetes (EKS) with zero-downtime rolling updates",
      "Implemented Terraform for infrastructure provisioning across staging and production environments",
      "Reduced deployment time by 40% and eliminated manual deployment errors through automated gate checks",
      "Integrated automated test gates preventing broken builds from reaching production",
    ],
    tech: ["Jenkins", "GitHub Actions", "Docker", "Kubernetes", "Terraform", "AWS EKS"],
    github: "https://github.com/WambuguJoseph-14",
    icon: GitBranch,
  },
  {
    id: 2,
    category: "AI Automation",
    categoryColor: "text-purple-700 dark:text-purple-300 bg-purple-100 dark:bg-purple-950/60",
    title: "Intelligent Document Processing & ITSM Automation System",
    description: "AI-powered document processing system that automates data extraction, validation, and routing for business operations.",
    bullets: [
      "Integrated OpenAI API for intelligent document classification, data extraction, and ticket routing",
      "Engineered automated routing rules and escalation pathways using n8n and Zapier workflows",
      "Connected to Jira Service Management for auto-ticket creation from processed documents",
      "Reduced manual document handling by 30% and resolved systemic data discrepancies across platforms",
      "Deployed audit-ready custom reporting dashboards for compliance and operational visibility",
    ],
    tech: ["n8n", "Python", "OpenAI API", "Zapier", "Jira", "AWS Lambda"],
    github: "https://github.com/WambuguJoseph-14",
    icon: Bot,
  },
  {
    id: 3,
    category: "IT Support",
    categoryColor: "text-green-700 dark:text-green-300 bg-green-100 dark:bg-green-950/60",
    title: "Cloud-Based Helpdesk with Automated Escalation",
    description: "Cloud-based ITSM system with automated ticket routing, SLA monitoring, and multi-channel escalation for a multi-site organisation.",
    bullets: [
      "Configured Jira Service Management with custom workflows, queues, priorities, and SLA policies",
      "Built automated escalation rules reducing unresolved ticket count by 25% within first month",
      "Integrated email, chat, and phone channels into a single unified support queue",
      "Created 30+ knowledge-base self-service articles reducing repeat requests by 20%",
      "Implemented custom weekly reporting dashboards for service delivery metrics",
    ],
    tech: ["Jira Service Management", "n8n", "Microsoft 365", "Zapier", "Google Workspace"],
    github: "https://github.com/WambuguJoseph-14",
    icon: Headphones,
  },
  {
    id: 4,
    category: "Cloud Engineering",
    categoryColor: "text-blue-700 dark:text-blue-300 bg-blue-100 dark:bg-blue-950/60",
    title: "Multi-Cloud Infrastructure Deployment & Cost Optimization",
    description: "Scalable, secure multi-cloud infrastructure strategy across AWS and Azure, optimizing performance and reducing costs.",
    bullets: [
      "Provisioned and managed infrastructure across AWS and Azure using modular Terraform",
      "Implemented RBAC, IAM policies, and secrets management for full security compliance",
      "Deployed monitoring stack (Prometheus, Grafana, CloudWatch) for end-to-end observability",
      "Achieved 22% infrastructure cost reduction through right-sizing and S3/Blob lifecycle policies",
      "Documented architecture, runbooks, and disaster recovery procedures for operational handover",
    ],
    tech: ["AWS", "Azure", "Terraform", "Prometheus", "Grafana", "Docker", "Ansible"],
    github: "https://github.com/WambuguJoseph-14",
    icon: Cloud,
  },
  {
    id: 5,
    category: "AI Automation",
    categoryColor: "text-purple-700 dark:text-purple-300 bg-purple-100 dark:bg-purple-950/60",
    title: "AI-Powered Support Automation for Business Operations",
    description: "Intelligent AI workflows automating IT and business support functions, connecting CRM, ITSM, and cloud platforms.",
    bullets: [
      "Built AI-driven chatbot for Tier 1 support routing using OpenAI API and webhook integrations",
      "Automated CRM lead and case workflows in HubSpot and Salesforce via API-first integrations",
      "Connected Slack and Microsoft Teams for real-time incident alerts and automated escalation",
      "Reduced L1 manual ticket handling by 40% through intelligent auto-classification",
      "Built event-driven workflows using n8n connecting 10+ enterprise SaaS platforms",
    ],
    tech: ["OpenAI API", "n8n", "HubSpot", "Salesforce", "Slack", "Microsoft Teams", "REST APIs"],
    github: "https://github.com/WambuguJoseph-14",
    icon: Zap,
  },
  {
    id: 6,
    category: "Cloud Engineering",
    categoryColor: "text-blue-700 dark:text-blue-300 bg-blue-100 dark:bg-blue-950/60",
    title: "Cloud User Lifecycle Management & Remote Support Platform",
    description: "Remote onboarding, offboarding, and access provisioning across Microsoft 365 and cloud directories for multi-region distributed teams.",
    bullets: [
      "Managed full user lifecycle across Microsoft 365, Azure AD, Google Workspace, OneDrive, and Dropbox",
      "Delivered Tier 1 helpdesk support for Windows and cloud environments across global remote teams",
      "Automated onboarding and offboarding workflows reducing provisioning time by 50%",
      "Enforced digital file organisation and data governance within shared cloud infrastructure",
      "Maintained strict data validation processes ensuring accuracy against baseline system of record",
    ],
    tech: ["Microsoft 365", "Azure AD", "Google Workspace", "OneDrive", "SharePoint", "PowerShell"],
    github: "https://github.com/WambuguJoseph-14",
    icon: Globe,
  },
];

const EXPERIENCE = [
  {
    title: "IT Support AI Trainer",
    company: "Misiko Solutions Inc.",
    location: "Remote",
    period: "Aug 2026 to Present",
    type: "Remote",
    current: true,
    responsibilities: [
      "Evaluated and annotated LLM outputs against versioned guidelines, checking technical accuracy and flagging errors and ambiguous-sounding but incorrect responses for engineering review",
      "Delivered Tier 1 and Tier 2 support for internal teams and platform users, documenting clear diagnostic reasoning for each issue",
      "Independently managed high-volume ticket queues while consistently meeting SLA targets in a fully remote environment",
      "Authored internal documentation and FAQs to support onboarding and troubleshooting for distributed remote teams",
    ],
  },
  {
    title: "AI Trainer Specialist",
    company: "Aligner",
    location: "San Francisco Bay Area · Remote",
    period: "Feb 2026 to Oct 2026",
    type: "Remote",
    current: false,
    responsibilities: [
      "Provided specialised remote technical support for AI platform users, independently resolving hardware, software, and connectivity issues",
      "Partnered with platform teams to troubleshoot user-facing workflows and system integrations, documenting recurring issues and escalating complex cases with clear diagnostic context",
      "Managed high-volume queues in a fast-paced environment while meeting or exceeding SLA targets",
      "Authored troubleshooting documentation to improve team onboarding efficiency and speed up resolution",
    ],
  },
  {
    title: "IT Support Specialist",
    company: "Smart Imagination Technologies",
    location: "Nairobi, Kenya · Remote",
    period: "May 2023 to Jun 2026",
    type: "Remote",
    current: false,
    responsibilities: [
      "Supported 50+ clients remotely across Windows and macOS via chat, phone, and ticketing, with a 90%+ first response rate under strict SLA monitoring",
      "Managed user lifecycle processes across Active Directory and Microsoft 365, including onboarding, account creation, deactivation, and profile management",
      "Ran patch management, software updates, and vulnerability remediation, validating endpoint behaviour and using structured decision trees to diagnose configuration errors",
      "Documented incidents and resolutions in Jira Service Management, maintaining precise records for audit and quality tracking",
    ],
  },
  {
    title: "Assistant IT Administrator",
    company: "Baker Tilly Kenya",
    location: "Nairobi, Kenya",
    period: "Aug 2018 to May 2025",
    type: "Full-time",
    current: false,
    responsibilities: [
      "Supported 100+ users across multiple branches, resolving 20+ Tier 1 and Tier 2 tickets weekly through root cause and incident analysis",
      "Escalated complex cases to vendors and specialists with complete diagnostic context",
      "Handled secure onboarding and enforced Active Directory access-rights baselines for consistent user permissions",
      "Supported remote and hybrid staff through web-based troubleshooting, drive mapping, credential resets, firmware updates, patch management, and endpoint connectivity troubleshooting",
      "Authored SOPs, user guides, and knowledge-base content documenting the reasoning behind each diagnostic step",
    ],
  },
  {
    title: "Application Executive",
    company: "Endeavour Africa Ltd",
    location: "Nairobi, Kenya",
    period: "Jul 2015 to Jul 2018",
    type: "Full-time",
    current: false,
    responsibilities: [
      "Coordinated workstation provisioning, hardware testing, and peripheral setup across multi-site client deployments, including basic networking troubleshooting",
      "Performed functional testing and managed high-volume, precision-focused data entry to identify discrepancies and reduce errors",
    ],
  },
];

const OTHER_EXP = [
  { title: "IT Support Engineer (Internship)", company: "Endeavour Africa Ltd", year: "2015" },
  { title: "Graduate Trainee", company: "SevenSeas Technologies Group", year: "Jul to Aug 2013" },
];

const CERTIFICATIONS = [
  { name: "AWS re/Start Graduate", issuer: "AWS Skillbuilder", year: "2026", badge: "AWS", color: "bg-orange-100 dark:bg-orange-950/50 text-orange-700 dark:text-orange-400" },
  { name: "Oracle Cloud and AI", issuer: "Coursera", year: "2026", badge: "OCI", color: "bg-red-100 dark:bg-red-950/50 text-red-700 dark:text-red-400" },
  { name: "Google Workspace Administrator", issuer: "Coursera", year: "2025", badge: "GCP", color: "bg-blue-100 dark:bg-blue-950/50 text-blue-700 dark:text-blue-400" },
  { name: "Google IT Support", issuer: "Coursera", year: "2025", badge: "GCP", color: "bg-blue-100 dark:bg-blue-950/50 text-blue-700 dark:text-blue-400" },
  { name: "Introduction to GenAI for Business Process Automation", issuer: "SkillUp Online", year: "2025", badge: "AI", color: "bg-purple-100 dark:bg-purple-950/50 text-purple-700 dark:text-purple-400" },
  { name: "Introduction to Microsoft Azure Cloud Services", issuer: "Coursera", year: "2024", badge: "Azure", color: "bg-sky-100 dark:bg-sky-950/50 text-sky-700 dark:text-sky-400" },
  { name: "Google Cloud Digital Leader Training", issuer: "Coursera", year: "2022", badge: "GCP", color: "bg-green-100 dark:bg-green-950/50 text-green-700 dark:text-green-400" },
  { name: "Cisco Certified Network Associate (CCNA)", issuer: "AFRALTI", year: "2018", badge: "Cisco", color: "bg-teal-100 dark:bg-teal-950/50 text-teal-700 dark:text-teal-400" },
];

// ── CHAT BOT ─────────────────────────────────────────────────────────────────

function getBotResponse(message: string): string {
  const msg = message.toLowerCase().trim();

  if (!msg || msg.includes("hello") || msg.includes("hi") || msg.includes("hey")) {
    return "Hello! I'm Joseph's AI assistant. I can help you learn about his skills, experience, projects, certifications, and how to get in touch. What would you like to know?";
  }
  if (msg.includes("experience") || msg.includes("work history") || msg.includes("worked")) {
    return "Joseph has 7+ years of IT experience.\n\n• IT Support AI Trainer at Misiko Solutions Inc. (Aug 2026 to Present)\n• AI Trainer Specialist at Aligner (Feb 2026 to Oct 2026)\n• IT Support Specialist at Smart Imagination Technologies (May 2023 to Jun 2026)\n• Assistant IT Administrator at Baker Tilly Kenya (Aug 2018 to May 2025)\n\nHe holds a BSc in Computer Science & Mathematics from Catholic University of Eastern Africa (2015).";
  }
  if (msg.includes("skill") || msg.includes("techno") || msg.includes("stack") || msg.includes("tool")) {
    return "Joseph is skilled across multiple domains:\n\n• Cloud: AWS, Azure, GCP, Oracle OCI\n• DevOps: Docker, Kubernetes, Terraform, Jenkins, GitHub Actions\n• AI & Automation: n8n, Zapier, Make, OpenAI API, Python\n• IT Support: Jira, Active Directory, M365, Windows Server, Linux\n• Monitoring: Prometheus, Grafana, ELK Stack\n• Frameworks: ITIL v4, GitOps (ArgoCD)";
  }
  if (msg.includes("project") || msg.includes("built") || msg.includes("portfolio")) {
    return "Joseph has 6 key projects:\n\n1. CI/CD Pipeline Automation (DevOps), 40% faster deployments\n2. Intelligent Document Processing and ITSM Automation (AI), 30% less manual handling\n3. Cloud-Based Helpdesk System (IT Support), 25% fewer unresolved tickets\n4. Multi-Cloud Infrastructure (Cloud), 22% cost reduction\n5. AI-Powered Business Support Automation (AI)\n6. Cloud User Lifecycle Management (Cloud), 50% faster provisioning\n\nAll linked to: github.com/WambuguJoseph-14";
  }
  if (msg.includes("certif") || msg.includes("qualif") || msg.includes("aws") || msg.includes("cert")) {
    return "Joseph holds 8 professional certifications:\n\n• AWS re/Start Graduate (2026)\n• Oracle Cloud and AI from Coursera (2026)\n• Google Workspace Administrator from Coursera (2025)\n• Google IT Support Professional from Coursera (2025)\n• GenAI for Business Process Automation from SkillUp (2025)\n• Microsoft Azure Cloud Services from Coursera (2024)\n• Google Cloud Digital Leader from Coursera (2022)\n• Cisco CCNA from AFRALTI (2018)";
  }
  if (msg.includes("contact") || msg.includes("reach") || msg.includes("hire") || msg.includes("email") || msg.includes("phone") || msg.includes("whatsapp")) {
    return "You can reach Joseph through:\n\n• WhatsApp: +254 713 333 852\n• Email: wambugu.joseph14@gmail.com\n• Phone: +254 713 333 852\n• LinkedIn: linkedin.com/in/joseph-wambugu/\n• GitHub: github.com/WambuguJoseph-14\n\nHe typically responds within 24 hours and is open to remote opportunities globally.";
  }
  if (msg.includes("devops") || msg.includes("ci/cd") || msg.includes("pipeline") || msg.includes("kubernetes") || msg.includes("docker") || msg.includes("terraform")) {
    return "Joseph has hands-on DevOps capabilities including:\n\n• CI/CD pipelines: Jenkins, GitHub Actions, GitLab CI\n• Containerization: Docker and Kubernetes (EKS, AKS, GKE, OKE)\n• Infrastructure as Code: Terraform and Ansible\n• GitOps workflows: ArgoCD, Helm, Kustomize\n• Cloud-native CI: AWS CodePipeline, Azure DevOps, OCI DevOps\n\nHe is actively working toward AWS Certified DevOps Engineer and CKA certifications.";
  }
  if (msg.includes("ai") || msg.includes("automation") || msg.includes("n8n") || msg.includes("zapier") || msg.includes("openai")) {
    return "Joseph specializes in AI automation for business and IT:\n\n• Workflow automation with n8n, Zapier, and Make\n• OpenAI API integration for intelligent document processing\n• AI-driven ticket classification and routing\n• Chatbot development for IT support and customer service\n• Prompt engineering for enterprise AI workflows\n• Python and FastAPI for automation APIs";
  }
  if (msg.includes("available") || msg.includes("open to") || msg.includes("remote") || msg.includes("job") || msg.includes("opportunit")) {
    return "Yes! Joseph is currently open to new remote opportunities globally. He is particularly interested in roles in:\n\n• DevOps Engineering\n• AI Automation Engineering\n• Cloud Engineering\n• IT Support (L1 and L2)\n\nBased in Nairobi, Kenya, he is fully equipped for remote work with proven experience supporting global teams across multiple time zones.";
  }
  if (msg.includes("education") || msg.includes("degree") || msg.includes("university") || msg.includes("study")) {
    return "Joseph holds a Bachelor of Science in Computer Science & Mathematics from Catholic University of Eastern Africa (2015). He also earned a Cisco CCNA from AFRALTI (2018), and has since accumulated 7 additional professional certifications in cloud platforms and AI automation.";
  }
  if (msg.includes("location") || msg.includes("based") || msg.includes("nairobi") || msg.includes("kenya")) {
    return "Joseph is based in Nairobi, Kenya. He has extensive experience working with remote and distributed global teams across different time zones, making him well-suited for fully remote positions anywhere in the world.";
  }
  return "Great question! I can help you learn about Joseph's skills, work experience, projects, certifications, contact information, or availability for new roles. What would you like to explore?";
}

// ── NAVBAR ───────────────────────────────────────────────────────────────────

function Navbar({
  page, setPage, dark, setDark, mobileOpen, setMobileOpen,
}: {
  page: Page; setPage: (p: Page) => void;
  dark: boolean; setDark: (d: boolean) => void;
  mobileOpen: boolean; setMobileOpen: (o: boolean) => void;
}) {
  const links: { id: Page; label: string }[] = [
    { id: "home", label: "Home" },
    { id: "about", label: "About" },
    { id: "skills", label: "Skills" },
    { id: "projects", label: "Projects" },
    { id: "resume", label: "Resume" },
    { id: "contact", label: "Contact" },
  ];

  return (
    <nav className="fixed top-0 left-0 right-0 z-50 bg-background/90 backdrop-blur-md border-b border-border">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 h-16 flex items-center justify-between">
        <button
          onClick={() => { setPage("home"); setMobileOpen(false); window.scrollTo({ top: 0, behavior: "smooth" }); }}
          className="group flex items-center gap-2.5"
          aria-label="Go to home page"
        >
          <span className="relative flex-shrink-0">
            <span className="absolute -inset-0.5 rounded-full bg-gradient-to-tr from-primary/60 to-primary/10 opacity-70 blur-[2px] transition-opacity group-hover:opacity-100" aria-hidden="true" />
            <img
              src="/joseph-wambugu.jpg"
              alt=""
              className="relative h-8 w-8 rounded-full border border-background object-cover object-center ring-1 ring-primary/30"
            />
          </span>
          <span
            className="font-bold text-base tracking-tight text-foreground group-hover:text-primary transition-colors"
            style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}
          >
            Joseph Wambugu
          </span>
        </button>

        <div className="hidden md:flex items-center gap-0.5">
          {links.map(link => (
            <button
              key={link.id}
              onClick={() => setPage(link.id)}
              className={`px-3 py-1.5 rounded-md text-sm font-medium transition-all duration-150 ${
                page === link.id
                  ? "bg-primary text-primary-foreground"
                  : "text-muted-foreground hover:text-foreground hover:bg-accent"
              }`}
            >
              {link.label}
            </button>
          ))}
        </div>

        <div className="flex items-center gap-1.5">
          <button
            onClick={() => setDark(!dark)}
            className="p-2 rounded-md text-muted-foreground hover:text-foreground hover:bg-accent transition-all"
            aria-label="Toggle dark mode"
          >
            {dark ? <Sun size={17} /> : <Moon size={17} />}
          </button>
          <button
            onClick={() => setMobileOpen(!mobileOpen)}
            className="md:hidden p-2 rounded-md text-muted-foreground hover:text-foreground hover:bg-accent transition-all"
          >
            {mobileOpen ? <X size={17} /> : <Menu size={17} />}
          </button>
        </div>
      </div>

      {mobileOpen && (
        <div className="md:hidden bg-background border-b border-border px-4 pb-3 pt-1">
          {links.map(link => (
            <button
              key={link.id}
              onClick={() => { setPage(link.id); setMobileOpen(false); }}
              className={`w-full text-left px-3 py-2.5 rounded-md text-sm font-medium mb-0.5 transition-all ${
                page === link.id
                  ? "bg-primary text-primary-foreground"
                  : "text-muted-foreground hover:text-foreground hover:bg-accent"
              }`}
            >
              {link.label}
            </button>
          ))}
        </div>
      )}
    </nav>
  );
}

// ── WORKFLOW DIAGRAM ──────────────────────────────────────────────────────────

function WorkflowDiagram() {
  return (
    <section className="py-14">
      <div className="max-w-7xl mx-auto px-4 sm:px-6">
        <p className="text-xs font-bold text-primary uppercase tracking-widest mb-2">Process</p>
        <h2 className="text-3xl font-black text-foreground mb-2" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>How I Work</h2>
        <p className="text-muted-foreground mb-7 max-w-xl text-sm">One delivery path from request intake to monitored operations, with automation and feedback built in at every stage.</p>

        <div className="rounded-2xl border border-border bg-card p-4 sm:p-6">
          <div className="flex flex-wrap items-center justify-between gap-3 mb-4">
            <div className="text-xs font-bold uppercase tracking-widest text-muted-foreground">Delivery architecture</div>
            <div className="flex items-center gap-4 text-[11px] text-muted-foreground">
              <span className="inline-flex items-center gap-1.5">
                <span className="w-3 h-0.5 rounded bg-primary" /> Critical path
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span className="w-3 h-3 rounded border border-border bg-background" /> Boundary
              </span>
            </div>
          </div>

          <div className="overflow-x-auto pb-2">
            <div className="min-w-[860px] grid grid-cols-[1fr_auto_1fr_auto_1fr_auto_1fr] gap-2 items-stretch">
              {WORKFLOW_STAGES.map((stage, i) => (
                <Fragment key={stage.label}>
                  <div className="rounded-xl border border-border bg-background p-3 flex flex-col">
                    <div className="flex items-center gap-2 mb-3">
                      <span className="w-7 h-7 rounded-md bg-secondary flex items-center justify-center">
                        <stage.icon size={14} className="text-primary" />
                      </span>
                      <span className="text-[11px] font-bold uppercase tracking-wide text-muted-foreground">{stage.label}</span>
                    </div>
                    <div className="space-y-2 flex-1">
                      {stage.nodes.map(node => (
                        <div key={node.title} className="rounded-lg border border-border bg-card px-3 py-2">
                          <div className="text-xs font-semibold text-foreground">{node.title}</div>
                          <div className="text-[11px] text-muted-foreground">{node.desc}</div>
                        </div>
                      ))}
                    </div>
                  </div>
                  {i < WORKFLOW_STAGES.length - 1 && (
                    <div className="flex flex-col items-center justify-center gap-1 px-1">
                      <span className="text-[10px] font-bold uppercase tracking-wide text-primary">{stage.edge}</span>
                      <ArrowRight size={16} className="text-primary" />
                    </div>
                  )}
                </Fragment>
              ))}
            </div>
          </div>

          <div className="mt-4 flex items-start gap-2 rounded-lg border border-dashed border-border bg-secondary/40 px-3 py-2.5 text-xs text-muted-foreground">
            <RefreshCw size={13} className="text-primary flex-shrink-0 mt-0.5" />
            <span><strong className="text-foreground font-semibold">Feedback loop:</strong> monitoring signals and SLA reviews feed back into triage rules and runbooks.</span>
          </div>
        </div>

        <p className="mt-3 text-xs text-muted-foreground max-w-3xl">
          A single critical path from request intake to monitored delivery. Each boundary groups the tools used at that stage, while the feedback loop keeps automation and documentation current.
        </p>
      </div>
    </section>
  );
}

// ── HOME PAGE ─────────────────────────────────────────────────────────────────

function HomePage({ setPage }: { setPage: (p: Page) => void }) {
  const [roleIndex, setRoleIndex] = useState(0);
  const [visible, setVisible] = useState(true);

  useEffect(() => {
    const id = setInterval(() => {
      setVisible(false);
      setTimeout(() => {
        setRoleIndex(i => (i + 1) % ROLES.length);
        setVisible(true);
      }, 350);
    }, 3000);
    return () => clearInterval(id);
  }, []);

  return (
    <div className="pt-16">
      {/* Hero */}
      <section className="min-h-screen flex items-center relative overflow-hidden">
        <div className="absolute inset-0 pointer-events-none">
          <div className="absolute top-1/3 right-0 w-[500px] h-[500px] rounded-full bg-primary/5 blur-3xl -translate-y-1/2 translate-x-1/3" />
          <div className="absolute bottom-0 left-0 w-[400px] h-[400px] rounded-full bg-primary/5 blur-3xl translate-y-1/3 -translate-x-1/4" />
        </div>

        <div className="max-w-7xl mx-auto px-4 sm:px-6 py-14 relative z-10 w-full">
          <div className="grid lg:grid-cols-5 gap-8 items-center">
            <div className="lg:col-span-3">
              <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-green-100 dark:bg-green-950/40 text-green-700 dark:text-green-400 text-xs font-semibold mb-6 border border-green-200 dark:border-green-800">
                <span className="w-1.5 h-1.5 rounded-full bg-green-500 animate-pulse" />
                Open to Remote Opportunities
              </div>

              <h1
                className="text-5xl sm:text-6xl lg:text-7xl font-black text-foreground mb-3 leading-none tracking-tight"
                style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}
              >
                Joseph
                <br />
                <span className="text-primary">Wambugu</span>
              </h1>

              <div className="h-10 mb-5 overflow-hidden">
                <p
                  className="text-xl sm:text-2xl font-semibold text-muted-foreground transition-all duration-300"
                  style={{ opacity: visible ? 1 : 0, transform: visible ? "translateY(0)" : "translateY(8px)" }}
                >
                  {ROLES[roleIndex]}
                </p>
              </div>

              <p className="text-base text-muted-foreground leading-relaxed mb-6 max-w-xl">
                Multi-cloud technology professional with 7+ years of experience spanning DevOps engineering, AI automation, cloud infrastructure, and IT support. Passionate about building scalable systems and delivering exceptional service to global teams.
              </p>

              <div className="flex flex-wrap gap-1.5 mb-8">
                {CLOUDS.map(cloud => (
                  <span key={cloud} className="px-3 py-1 rounded-full border border-border bg-card text-xs font-bold text-muted-foreground">
                    {cloud}
                  </span>
                ))}
              </div>

              <div className="flex flex-wrap gap-3">
                <button
                  onClick={() => setPage("projects")}
                  className="inline-flex items-center gap-2 px-6 py-3 rounded-lg bg-primary text-primary-foreground font-semibold hover:opacity-90 transition-opacity text-sm"
                >
                  View Projects <ArrowRight size={15} />
                </button>
                <button
                  onClick={() => setPage("contact")}
                  className="inline-flex items-center gap-2 px-6 py-3 rounded-lg border border-border text-foreground font-semibold hover:bg-accent transition-colors text-sm"
                >
                  Get in Touch
                </button>
                <a
                  href={RESUME_URL}
                  download={RESUME_FILENAME}
                  className="inline-flex items-center gap-2 px-6 py-3 rounded-lg border border-border text-foreground font-semibold hover:bg-accent transition-colors text-sm"
                >
                  <Download size={15} />
                  Download Resume
                </a>
              </div>
            </div>

            <div className="lg:col-span-2">
              {/* Portrait: circular crop, gradient ring, and soft glow so the
                  photo blends into the page instead of sitting as a hard box. */}
              <div className="relative mx-auto w-52 sm:w-64 lg:-top-12 lg:w-full lg:max-w-[17rem]">
                <div className="absolute -inset-5 rounded-full bg-primary/15 blur-2xl" aria-hidden="true" />
                <motion.div
                  initial={{ opacity: 0, scale: 0.94 }}
                  animate={{ opacity: 1, scale: 1 }}
                  transition={{ duration: 0.45, delay: 0.1 }}
                  className="relative rounded-full bg-gradient-to-tr from-primary via-primary/50 to-primary/10 p-[3px] shadow-xl shadow-primary/10"
                >
                  <div className="rounded-full bg-background p-1.5">
                    <img
                      src="/joseph-wambugu.jpg"
                      alt="Portrait of Joseph Wambugu"
                      className="aspect-square w-full rounded-full object-cover object-center"
                      loading="eager"
                    />
                  </div>
                </motion.div>
                <div className="absolute -bottom-3 left-1/2 -translate-x-1/2 inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border border-green-200 bg-green-100 px-3 py-1 text-[11px] font-semibold text-green-700 shadow-sm dark:border-green-800 dark:bg-green-950/80 dark:text-green-400">
                  <span className="h-1.5 w-1.5 rounded-full bg-green-500 animate-pulse" />
                  Available for remote work
                </div>
              </div>

              <div className="grid grid-cols-2 gap-3 mt-9">
                {STATS.map((stat, i) => (
                  <motion.div
                    key={stat.label}
                    initial={{ opacity: 0, y: 20 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: i * 0.1 + 0.2 }}
                    className="bg-card border border-border rounded-2xl p-4 text-center"
                  >
                    <div
                      className="text-2xl sm:text-3xl font-black text-primary mb-1"
                      style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}
                    >
                      {stat.value}
                    </div>
                    <div className="text-xs text-muted-foreground font-medium">{stat.label}</div>
                  </motion.div>
                ))}
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* What I Do */}
      <section className="py-14 bg-secondary/30">
        <div className="max-w-7xl mx-auto px-4 sm:px-6">
          <p className="text-xs font-bold text-primary uppercase tracking-widest mb-2">Expertise</p>
          <h2 className="text-3xl font-black text-foreground mb-2" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>What I Do</h2>
          <p className="text-muted-foreground mb-7 max-w-xl text-sm">Combining technical depth with customer-facing experience across four complementary technology domains.</p>

          <div className="grid sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {[
              { icon: GitBranch, title: "DevOps Engineering", desc: "CI/CD pipelines, container orchestration, IaC, and automation for faster, more reliable software delivery.", accent: "text-orange-600 dark:text-orange-400", bg: "bg-orange-50 dark:bg-orange-950/30", border: "border-orange-200 dark:border-orange-800" },
              { icon: Bot, title: "AI Automation", desc: "Intelligent workflows using n8n, Zapier, OpenAI API, and Python to automate business and IT operations.", accent: "text-purple-600 dark:text-purple-400", bg: "bg-purple-50 dark:bg-purple-950/30", border: "border-purple-200 dark:border-purple-800" },
              { icon: Cloud, title: "Cloud Engineering", desc: "Multi-cloud infrastructure on AWS, Azure, GCP, and OCI with security, scalability, and cost optimization.", accent: "text-blue-600 dark:text-blue-400", bg: "bg-blue-50 dark:bg-blue-950/30", border: "border-blue-200 dark:border-blue-800" },
              { icon: Headphones, title: "IT Support (L1 and L2)", desc: "Enterprise helpdesk, ITSM workflows, endpoint security, and remote technical support for distributed teams.", accent: "text-green-600 dark:text-green-400", bg: "bg-green-50 dark:bg-green-950/30", border: "border-green-200 dark:border-green-800" },
            ].map(item => (
              <div key={item.title} className={`${item.bg} ${item.border} border rounded-xl p-5 hover:shadow-sm transition-shadow`}>
                <item.icon className={`${item.accent} mb-4`} size={26} />
                <h3 className="font-bold text-foreground mb-2 text-sm">{item.title}</h3>
                <p className="text-xs text-muted-foreground leading-relaxed">{item.desc}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      <WorkflowDiagram />

      {/* Multi-cloud */}
      <section className="py-14">
        <div className="max-w-7xl mx-auto px-4 sm:px-6">
          <p className="text-xs font-bold text-primary uppercase tracking-widest mb-2">Multi-Cloud</p>
          <h2 className="text-3xl font-black text-foreground mb-2" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>Cloud Expertise</h2>
          <p className="text-muted-foreground mb-7 max-w-xl text-sm">Hands-on experience across the four major cloud providers, with a focus on IaC, security, and operational excellence.</p>

          <div className="grid sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {[
              { name: "Amazon Web Services", short: "AWS", desc: "EC2, S3, Lambda, IAM, EKS, CloudWatch, CodePipeline, RDS", textColor: "text-orange-500", border: "border-orange-200 dark:border-orange-800" },
              { name: "Microsoft Azure", short: "Azure", desc: "VMs, App Services, Azure AD, AKS, Logic Apps, Azure DevOps", textColor: "text-blue-500", border: "border-blue-200 dark:border-blue-800" },
              { name: "Google Cloud Platform", short: "GCP", desc: "Compute Engine, Cloud Storage, GKE, Cloud Functions, IAM", textColor: "text-green-500", border: "border-green-200 dark:border-green-800" },
              { name: "Oracle Cloud Infrastructure", short: "OCI", desc: "Compute, VCN, Object Storage, IAM, OKE, OCI DevOps, Functions", textColor: "text-red-500", border: "border-red-200 dark:border-red-800" },
            ].map(cloud => (
              <div key={cloud.name} className={`bg-card rounded-xl p-5 border ${cloud.border} hover:shadow-sm transition-shadow`}>
                <div className={`text-3xl font-black mb-2 ${cloud.textColor}`} style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>{cloud.short}</div>
                <div className="font-bold text-sm text-foreground mb-2">{cloud.name}</div>
                <p className="text-xs text-muted-foreground leading-relaxed">{cloud.desc}</p>
              </div>
            ))}
          </div>
        </div>
      </section>
    </div>
  );
}

// ── ABOUT PAGE ────────────────────────────────────────────────────────────────

function AboutPage() {
  return (
    <div className="pt-16 min-h-screen">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-12">
        <div className="grid lg:grid-cols-3 gap-8">
          <div className="lg:col-span-2">
            <p className="text-xs font-bold text-primary uppercase tracking-widest mb-3">About Me</p>
            <h1 className="text-4xl sm:text-5xl font-black text-foreground mb-8 leading-tight" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>
              Building the future,<br />one deployment at a time.
            </h1>

            <div className="space-y-4 text-muted-foreground leading-relaxed text-sm">
              <p>
                I'm <strong className="text-foreground font-semibold">Joseph Wambugu</strong>, a multi-skilled technology professional based in Nairobi, Kenya, with over 7 years of hands-on experience at the intersection of DevOps engineering, AI automation, cloud infrastructure, and enterprise IT support. My journey began with a Bachelor's degree in Computer Science & Mathematics and has since evolved through a series of progressively challenging roles spanning IT administration, cloud migrations, and intelligent automation.
              </p>
              <p>
                What sets me apart is my ability to bridge the gap between technical complexity and human impact. I don't just deploy infrastructure. I design systems that empower people to work more effectively. Whether I'm building a CI/CD pipeline that eliminates manual deployment errors, implementing an AI-powered ticket routing system that cuts resolution times, or providing frontline IT support that keeps a business running at 99% uptime, my focus is always on delivering measurable outcomes.
              </p>
              <p>
                My multi-cloud experience across <strong className="text-foreground font-semibold">AWS, Azure, Google Cloud Platform, and Oracle Cloud Infrastructure (OCI)</strong> gives me a vendor-agnostic perspective increasingly valuable in today's hybrid enterprise landscape. I believe in choosing the right tool for the job, not simply the most popular one.
              </p>
              <p>
                As an <strong className="text-foreground font-semibold">AI Automation Engineer</strong>, I'm actively building intelligent workflows that connect enterprise platforms such as CRMs, ITSM tools, cloud services, and communication channels into cohesive automated systems that reduce manual overhead and improve operational efficiency for businesses of all sizes.
              </p>
              <p>
                I'm also deeply committed to continuous learning. My certifications in AWS, Azure, Google Cloud, Oracle Cloud AI, and Generative AI for business automation reflect my drive to stay at the frontier of technology, while my customer service background ensures I never lose sight of the human dimension of technical work.
              </p>
            </div>

            <div className="mt-10 pt-8 border-t border-border">
              <h2 className="text-lg font-bold text-foreground mb-4">My Philosophy</h2>
              <blockquote className="border-l-4 border-primary pl-5 text-foreground italic text-base leading-relaxed">
                "Technology should simplify, not complicate. The best systems are the ones people barely notice because they just work."
              </blockquote>
            </div>
          </div>

          <div className="space-y-4">
            <div className="bg-card border border-border rounded-xl p-5">
              <h3 className="font-bold text-foreground mb-4 text-sm">Quick Facts</h3>
              <ul className="space-y-3">
                {[
                  { icon: MapPin, label: "Nairobi, Kenya" },
                  { icon: Globe, label: "Remote-ready globally" },
                  { icon: Calendar, label: "7+ years in IT" },
                  { icon: Award, label: "8 cloud certifications" },
                  { icon: Users, label: "100+ users supported" },
                  { icon: CheckCircle2, label: "99% system uptime delivered" },
                ].map(({ icon: Icon, label }) => (
                  <li key={label} className="flex items-center gap-3 text-xs text-muted-foreground">
                    <Icon size={14} className="text-primary flex-shrink-0" />
                    {label}
                  </li>
                ))}
              </ul>
            </div>

            <div className="bg-card border border-border rounded-xl p-5">
              <h3 className="font-bold text-foreground mb-4 text-sm">Languages</h3>
              <div className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <span className="text-foreground">English</span>
                  <span className="text-muted-foreground">Fluent</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-foreground">Swahili</span>
                  <span className="text-muted-foreground">Native</span>
                </div>
              </div>
            </div>

            <div className="bg-card border border-border rounded-xl p-5">
              <h3 className="font-bold text-foreground mb-4 text-sm">Core Domains</h3>
              <div className="flex flex-wrap gap-1.5">
                {["DevOps", "AI Automation", "Cloud Engineering", "IT Support L1 and L2", "Customer Service", "ITSM", "IaC", "Remote Support"].map(d => (
                  <span key={d} className="text-xs px-2.5 py-1 rounded-full bg-secondary text-secondary-foreground border border-border">{d}</span>
                ))}
              </div>
            </div>

            <div className="bg-primary/5 border border-primary/20 rounded-xl p-5">
              <h3 className="font-bold text-foreground mb-1 text-sm">Open to Opportunities</h3>
              <p className="text-xs text-muted-foreground mb-4">Available for remote roles in DevOps, Cloud, AI Automation, and IT Support.</p>
              <a
                href="https://wa.me/254713333852"
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-2 w-full justify-center px-4 py-2.5 rounded-lg bg-green-600 text-white text-sm font-semibold hover:bg-green-700 transition-colors"
              >
                <MessageCircle size={15} />
                Chat on WhatsApp
              </a>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

// ── SKILLS PAGE ───────────────────────────────────────────────────────────────

function SkillsPage() {
  const [tab, setTab] = useState<"technical" | "soft">("technical");

  return (
    <div className="pt-16 min-h-screen">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-12">
        <p className="text-xs font-bold text-primary uppercase tracking-widest mb-3">Skills & Expertise</p>
        <h1 className="text-4xl sm:text-5xl font-black text-foreground mb-3" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>Technical Toolkit</h1>
        <p className="text-muted-foreground mb-8 max-w-2xl text-sm">A comprehensive view of tools, platforms, and methodologies across cloud, DevOps, AI automation, and IT support domains.</p>

        <div className="flex gap-2 mb-7">
          {(["technical", "soft"] as const).map(t => (
            <button
              key={t}
              onClick={() => setTab(t)}
              className={`px-5 py-2 rounded-lg text-sm font-semibold transition-all ${
                tab === t ? "bg-primary text-primary-foreground" : "bg-secondary text-secondary-foreground hover:bg-accent border border-border"
              }`}
            >
              {t === "technical" ? "Technical Skills" : "Soft Skills"}
            </button>
          ))}
        </div>

        {tab === "technical" ? (
          <div className="grid sm:grid-cols-2 xl:grid-cols-3 gap-5">
            {SKILL_CATEGORIES.map(cat => (
              <div key={cat.name} className={`${cat.bg} border ${cat.border} rounded-xl p-5`}>
                <div className="flex items-center gap-3 mb-5">
                  <cat.icon className={cat.accent} size={20} />
                  <h2 className={`font-bold text-xs uppercase tracking-wide ${cat.accent}`}>{cat.name}</h2>
                </div>
                <ul className="space-y-3">
                  {cat.skills.map(skill => (
                    <li key={skill.name}>
                      <div className="flex items-start gap-2">
                        <CheckCircle2 size={13} className={`${cat.accent} flex-shrink-0 mt-0.5`} />
                        <div>
                          <span className="text-sm font-semibold text-foreground">{skill.name}</span>
                          <p className="text-xs text-muted-foreground mt-0.5 leading-relaxed">{skill.desc}</p>
                        </div>
                      </div>
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
        ) : (
          <div className="grid sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {SOFT_SKILLS.map(skill => (
              <div key={skill.name} className="bg-card border border-border rounded-xl p-5 hover:border-primary/40 transition-colors">
                <h3 className="font-bold text-foreground mb-2 text-sm">{skill.name}</h3>
                <p className="text-xs text-muted-foreground leading-relaxed">{skill.desc}</p>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

// ── PROJECTS PAGE ─────────────────────────────────────────────────────────────

function ProjectsPage() {
  type FilterType = "All" | "DevOps" | "AI Automation" | "IT Support" | "Cloud Engineering";
  const [filter, setFilter] = useState<FilterType>("All");
  const cats: FilterType[] = ["All", "DevOps", "AI Automation", "IT Support", "Cloud Engineering"];
  const filtered = filter === "All" ? PROJECTS : PROJECTS.filter(p => p.category === filter);

  return (
    <div className="pt-16 min-h-screen">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-12">
        <p className="text-xs font-bold text-primary uppercase tracking-widest mb-3">Work</p>
        <h1 className="text-4xl sm:text-5xl font-black text-foreground mb-3" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>Projects</h1>
        <p className="text-muted-foreground mb-8 max-w-2xl text-sm">Real-world projects demonstrating technical depth and measurable business impact across DevOps, AI automation, cloud engineering, and IT support.</p>

        <div className="flex flex-wrap gap-2 mb-7">
          {cats.map(cat => (
            <button
              key={cat}
              onClick={() => setFilter(cat)}
              className={`px-4 py-1.5 rounded-lg text-sm font-semibold transition-all ${
                filter === cat ? "bg-primary text-primary-foreground" : "bg-secondary text-secondary-foreground hover:bg-accent border border-border"
              }`}
            >
              {cat}
            </button>
          ))}
        </div>

        <div className="grid lg:grid-cols-2 gap-5">
          {filtered.map(project => (
            <div key={project.id} className="bg-card border border-border rounded-xl overflow-hidden hover:border-primary/40 transition-all duration-200 group flex flex-col">
              <div className="p-5 flex-1 flex flex-col">
                <div className="flex items-start justify-between mb-4">
                  <span className={`text-xs font-bold px-2.5 py-1 rounded-full ${project.categoryColor}`}>
                    {project.category}
                  </span>
                  <project.icon className="text-muted-foreground group-hover:text-primary transition-colors flex-shrink-0" size={18} />
                </div>
                <h3 className="font-bold text-foreground text-base mb-2 leading-snug">{project.title}</h3>
                <p className="text-xs text-muted-foreground mb-4 leading-relaxed">{project.description}</p>

                <ul className="space-y-1.5 mb-5 flex-1">
                  {project.bullets.map((b, i) => (
                    <li key={i} className="flex items-start gap-2 text-xs text-muted-foreground leading-relaxed">
                      <ChevronRight size={12} className="text-primary flex-shrink-0 mt-0.5" />
                      {b}
                    </li>
                  ))}
                </ul>

                <div className="flex flex-wrap gap-1.5 mb-4">
                  {project.tech.map(t => (
                    <span key={t} className="text-xs px-2 py-0.5 rounded bg-secondary text-secondary-foreground border border-border" style={{ fontFamily: "JetBrains Mono, monospace" }}>{t}</span>
                  ))}
                </div>

                <a
                  href={project.github}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-1.5 text-sm font-semibold text-primary hover:underline"
                >
                  <Github size={14} />
                  View on GitHub <ExternalLink size={11} />
                </a>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

// ── RESUME PAGE ───────────────────────────────────────────────────────────────

function ResumePage() {
  return (
    <div className="pt-16 min-h-screen">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-12">
        <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4 mb-8">
          <div>
            <p className="text-xs font-bold text-primary uppercase tracking-widest mb-3">Resume</p>
            <h1 className="text-4xl sm:text-5xl font-black text-foreground" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>Career Overview</h1>
          </div>
          <a
            href={RESUME_URL}
            download={RESUME_FILENAME}
            className="inline-flex items-center gap-2 px-6 py-3 rounded-lg bg-primary text-primary-foreground font-semibold hover:opacity-90 transition-opacity text-sm flex-shrink-0"
          >
            <Download size={15} />
            Download PDF Resume
          </a>
        </div>

        <div className="grid lg:grid-cols-3 gap-7">
          <div className="lg:col-span-2 space-y-6">
            <div>
              <h2 className="text-base font-bold text-foreground mb-6 flex items-center gap-2">
                <Terminal size={16} className="text-primary" />
                Professional Experience
              </h2>
              <div className="relative space-y-4">
                <div className="absolute left-2 top-0 bottom-0 w-px bg-border" />

                {EXPERIENCE.map((exp, i) => (
                  <div key={i} className="relative pl-8">
                    <div className={`absolute left-0 top-1.5 w-5 h-5 rounded-full border-2 flex items-center justify-center ${exp.current ? "border-primary bg-primary" : "border-border bg-background"}`}>
                      {exp.current && <div className="w-2 h-2 rounded-full bg-white" />}
                    </div>
                    <div className="bg-card border border-border rounded-xl p-5">
                      <div className="flex flex-wrap items-start justify-between gap-2 mb-1">
                        <h3 className="font-bold text-foreground text-sm leading-snug flex-1">{exp.title}</h3>
                        <span className={`text-xs px-2 py-0.5 rounded-full flex-shrink-0 ${exp.current ? "bg-green-100 dark:bg-green-950/50 text-green-700 dark:text-green-400" : "bg-secondary text-secondary-foreground"}`}>
                          {exp.type}
                        </span>
                      </div>
                      <div className="flex flex-wrap gap-x-3 gap-y-1 text-xs text-muted-foreground mb-4">
                        <span className="font-bold text-primary">{exp.company}</span>
                        <span className="flex items-center gap-1"><MapPin size={10} /> {exp.location}</span>
                        <span className="flex items-center gap-1"><Calendar size={10} /> {exp.period}</span>
                      </div>
                      <ul className="space-y-1.5">
                        {exp.responsibilities.map((r, j) => (
                          <li key={j} className="flex items-start gap-2 text-xs text-muted-foreground leading-relaxed">
                            <ChevronRight size={11} className="text-primary flex-shrink-0 mt-0.5" />
                            {r}
                          </li>
                        ))}
                      </ul>
                    </div>
                  </div>
                ))}

                {OTHER_EXP.map((exp, i) => (
                  <div key={i} className="relative pl-8">
                    <div className="absolute left-0 top-1.5 w-5 h-5 rounded-full border-2 border-border bg-background" />
                    <div className="bg-secondary/50 border border-border rounded-xl p-4">
                      <div className="font-semibold text-sm text-foreground">{exp.title}</div>
                      <div className="text-xs text-muted-foreground mt-1">{exp.company} · {exp.year}</div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>

          <div className="space-y-6">
            <div>
              <h2 className="text-base font-bold text-foreground mb-5 flex items-center gap-2">
                <Award size={16} className="text-primary" />
                Education
              </h2>
              <div className="space-y-3">
                <div className="bg-card border border-border rounded-xl p-5">
                  <div className="font-bold text-sm text-foreground">Master of Artificial Intelligence</div>
                  <div className="text-xs text-muted-foreground mt-1">The University of Texas at Austin</div>
                  <div className="text-xs text-primary font-semibold mt-1">In Progress · Expected Dec 2028</div>
                </div>
                <div className="bg-card border border-border rounded-xl p-5">
                  <div className="font-bold text-sm text-foreground">BSc Computer Science & Mathematics</div>
                  <div className="text-xs text-muted-foreground mt-1">Catholic University of Eastern Africa</div>
                  <div className="text-xs text-primary font-semibold mt-1">2015</div>
                </div>
              </div>
            </div>

            <div>
              <h2 className="text-base font-bold text-foreground mb-5 flex items-center gap-2">
                <CheckCircle2 size={16} className="text-primary" />
                Certifications
              </h2>
              <div className="space-y-3">
                {CERTIFICATIONS.map((cert, i) => (
                  <div key={i} className="bg-card border border-border rounded-xl p-4">
                    <div className={`inline-block text-xs font-bold px-2 py-0.5 rounded mb-2 ${cert.color}`}>{cert.badge}</div>
                    <div className="font-semibold text-xs text-foreground leading-snug">{cert.name}</div>
                    <div className="flex justify-between mt-1">
                      <span className="text-xs text-muted-foreground">{cert.issuer}</span>
                      <span className="text-xs text-primary font-semibold">{cert.year}</span>
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <div>
              <h2 className="text-base font-bold text-foreground mb-5 flex items-center gap-2">
                <Server size={16} className="text-primary" />
                Tools & Technologies
              </h2>
              <div className="bg-card border border-border rounded-xl p-5">
                <div className="flex flex-wrap gap-1.5">
                  {["Active Directory", "Microsoft 365", "Entra ID", "Intune", "SSO", "MFA", "Windows 11", "macOS", "Linux", "PC Imaging", "Endpoint Security", "CCNA Networking", "PowerShell", "Bash", "Python", "n8n", "Zapier", "Make", "GitHub Actions", "Git", "Jira Service Management", "RCA", "ITIL v4", "Labelbox", "CVAT", "Label Studio"].map(t => (
                    <span key={t} className="text-xs px-2 py-0.5 rounded bg-secondary text-secondary-foreground border border-border" style={{ fontFamily: "JetBrains Mono, monospace" }}>{t}</span>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

// ── CONTACT PAGE ──────────────────────────────────────────────────────────────

function ContactPage() {
  const [form, setForm] = useState({ name: "", email: "", subject: "", message: "" });
  const [sent, setSent] = useState(false);

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    const mailto = `mailto:wambugu.joseph14@gmail.com?subject=${encodeURIComponent(form.subject || "Portfolio Contact")}&body=${encodeURIComponent(`Name: ${form.name}\nEmail: ${form.email}\n\n${form.message}`)}`;
    window.location.href = mailto;
    setSent(true);
    setTimeout(() => setSent(false), 5000);
  }

  return (
    <div className="pt-16 min-h-screen">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-12">
        <p className="text-xs font-bold text-primary uppercase tracking-widest mb-3">Get in Touch</p>
        <h1 className="text-4xl sm:text-5xl font-black text-foreground mb-3" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>Contact</h1>
        <p className="text-muted-foreground mb-8 max-w-xl text-sm">Open to remote opportunities globally. Have a project, role, or just want to connect? I'd love to hear from you.</p>

        <div className="grid lg:grid-cols-2 gap-7">
          <div className="space-y-4">
            <h2 className="font-bold text-foreground text-base mb-5">Connect on Social Media</h2>

            <a href="https://wa.me/254713333852" target="_blank" rel="noopener noreferrer"
              className="flex items-center gap-4 p-5 rounded-xl bg-green-50 dark:bg-green-950/30 border border-green-200 dark:border-green-800 hover:border-green-400 dark:hover:border-green-600 transition-all group">
              <div className="w-12 h-12 rounded-full bg-green-600 flex items-center justify-center flex-shrink-0 group-hover:scale-105 transition-transform">
                <MessageCircle size={20} className="text-white" />
              </div>
              <div>
                <div className="font-bold text-foreground text-sm">WhatsApp</div>
                <div className="text-xs text-muted-foreground">+254 713 333 852</div>
                <div className="text-xs text-green-600 dark:text-green-400 mt-0.5 font-medium">Click to open WhatsApp chat</div>
              </div>
            </a>

            <a href="https://www.linkedin.com/in/joseph-wambugu/" target="_blank" rel="noopener noreferrer"
              className="flex items-center gap-4 p-5 rounded-xl bg-blue-50 dark:bg-blue-950/30 border border-blue-200 dark:border-blue-800 hover:border-blue-400 dark:hover:border-blue-600 transition-all group">
              <div className="w-12 h-12 rounded-full bg-blue-600 flex items-center justify-center flex-shrink-0 group-hover:scale-105 transition-transform">
                <Linkedin size={20} className="text-white" />
              </div>
              <div>
                <div className="font-bold text-foreground text-sm">LinkedIn</div>
                <div className="text-xs text-muted-foreground">linkedin.com/in/joseph-wambugu/</div>
                <div className="text-xs text-blue-600 dark:text-blue-400 mt-0.5 font-medium">View professional profile</div>
              </div>
            </a>

            <a href="https://github.com/WambuguJoseph-14" target="_blank" rel="noopener noreferrer"
              className="flex items-center gap-4 p-5 rounded-xl bg-card border border-border hover:border-primary/50 transition-all group">
              <div className="w-12 h-12 rounded-full bg-gray-900 dark:bg-gray-700 flex items-center justify-center flex-shrink-0 group-hover:scale-105 transition-transform">
                <Github size={20} className="text-white" />
              </div>
              <div>
                <div className="font-bold text-foreground text-sm">GitHub</div>
                <div className="text-xs text-muted-foreground">github.com/WambuguJoseph-14</div>
                <div className="text-xs text-primary mt-0.5 font-medium">View projects and code</div>
              </div>
            </a>

            <div className="flex items-center gap-4 p-5 rounded-xl bg-card border border-border">
              <div className="w-12 h-12 rounded-full bg-primary flex items-center justify-center flex-shrink-0">
                <Mail size={20} className="text-primary-foreground" />
              </div>
              <div>
                <div className="font-bold text-foreground text-sm">Email</div>
                <div className="text-xs text-muted-foreground">wambugu.joseph14@gmail.com</div>
              </div>
            </div>

            <div className="flex items-center gap-4 p-5 rounded-xl bg-card border border-border">
              <div className="w-12 h-12 rounded-full bg-secondary flex items-center justify-center flex-shrink-0">
                <Phone size={20} className="text-foreground" />
              </div>
              <div>
                <div className="font-bold text-foreground text-sm">Phone</div>
                <div className="text-xs text-muted-foreground">+254 713 333 852</div>
              </div>
            </div>
          </div>

          <div>
            <h2 className="font-bold text-foreground text-base mb-5">Send a Message</h2>
            <form onSubmit={handleSubmit} className="bg-card border border-border rounded-xl p-5 space-y-4">
              <div>
                <label className="text-xs font-bold text-foreground block mb-1.5 uppercase tracking-wide">Your Name</label>
                <input
                  type="text" value={form.name} required
                  onChange={e => setForm(d => ({ ...d, name: e.target.value }))}
                  placeholder="Jane Smith"
                  className="w-full px-4 py-2.5 rounded-lg border border-border bg-background text-foreground text-sm focus:outline-none focus:ring-2 focus:ring-primary/30 placeholder:text-muted-foreground"
                />
              </div>
              <div>
                <label className="text-xs font-bold text-foreground block mb-1.5 uppercase tracking-wide">Your Email</label>
                <input
                  type="email" value={form.email} required
                  onChange={e => setForm(d => ({ ...d, email: e.target.value }))}
                  placeholder="jane@company.com"
                  className="w-full px-4 py-2.5 rounded-lg border border-border bg-background text-foreground text-sm focus:outline-none focus:ring-2 focus:ring-primary/30 placeholder:text-muted-foreground"
                />
              </div>
              <div>
                <label className="text-xs font-bold text-foreground block mb-1.5 uppercase tracking-wide">Subject</label>
                <input
                  type="text" value={form.subject}
                  onChange={e => setForm(d => ({ ...d, subject: e.target.value }))}
                  placeholder="Job Opportunity / Project Collaboration"
                  className="w-full px-4 py-2.5 rounded-lg border border-border bg-background text-foreground text-sm focus:outline-none focus:ring-2 focus:ring-primary/30 placeholder:text-muted-foreground"
                />
              </div>
              <div>
                <label className="text-xs font-bold text-foreground block mb-1.5 uppercase tracking-wide">Message</label>
                <textarea
                  value={form.message} required rows={5}
                  onChange={e => setForm(d => ({ ...d, message: e.target.value }))}
                  placeholder="Tell me about your opportunity or project..."
                  className="w-full px-4 py-2.5 rounded-lg border border-border bg-background text-foreground text-sm focus:outline-none focus:ring-2 focus:ring-primary/30 placeholder:text-muted-foreground resize-none"
                />
              </div>
              <button
                type="submit"
                className="w-full inline-flex items-center justify-center gap-2 px-6 py-3 rounded-lg bg-primary text-primary-foreground font-semibold hover:opacity-90 transition-opacity text-sm"
              >
                {sent ? <CheckCircle2 size={15} /> : <Send size={15} />}
                {sent ? "Opening Email Client..." : "Send via Email"}
              </button>
            </form>
          </div>
        </div>
      </div>
    </div>
  );
}

// ── FLOATING CHAT ASSISTANT ───────────────────────────────────────────────────

type ChatMsg = { role: "user" | "assistant"; content: string };

function FloatingChatAssistant() {
  const [open, setOpen] = useState(false);
  const [messages, setMessages] = useState<ChatMsg[]>([
    { role: "assistant", content: "Hello! I'm Joseph's AI assistant. I'm here to help you learn more about his skills, experience, and how he can add value to your team. What would you like to know?" },
  ]);
  const [input, setInput] = useState("");
  const [typing, setTyping] = useState(false);
  const bottomRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages, typing]);

  function send(text?: string) {
    const msg = (text || input).trim();
    if (!msg) return;
    setMessages(m => [...m, { role: "user", content: msg }]);
    setInput("");
    setTyping(true);
    setTimeout(() => {
      const response = getBotResponse(msg);
      setTyping(false);
      setMessages(m => [...m, { role: "assistant", content: response }]);
    }, 700 + Math.random() * 500);
  }

  const QUICK = [
    "What are Joseph's skills?",
    "Tell me about his experience",
    "What projects has he built?",
    "How can I contact him?",
  ];

  return (
    <div className="fixed bottom-4 right-4 sm:bottom-6 sm:right-6 z-[60]">
      {open && (
        <motion.section
          initial={{ opacity: 0, y: 16, scale: 0.97 }}
          animate={{ opacity: 1, y: 0, scale: 1 }}
          transition={{ duration: 0.18 }}
          className="absolute bottom-16 right-0 w-[calc(100vw-2rem)] sm:w-[390px] h-[min(560px,calc(100vh-7rem))] bg-card border border-border rounded-2xl shadow-2xl overflow-hidden flex flex-col"
          aria-label="Joseph's AI chat assistant"
        >
          <div className="flex items-center justify-between gap-3 px-4 py-3.5 bg-primary text-primary-foreground">
            <div className="flex items-center gap-3 min-w-0">
              <div className="w-9 h-9 rounded-full bg-white/15 flex items-center justify-center flex-shrink-0">
                <Bot size={18} />
              </div>
              <div className="min-w-0">
                <h2 className="text-sm font-bold leading-tight">Joseph's AI Assistant</h2>
                <p className="text-[11px] opacity-80 truncate">Ask about skills, experience, and availability</p>
              </div>
            </div>
            <button
              onClick={() => setOpen(false)}
              className="p-1.5 rounded-md hover:bg-white/15 transition-colors flex-shrink-0"
              aria-label="Close chat assistant"
            >
              <X size={17} />
            </button>
          </div>

          <div className="flex-1 overflow-y-auto p-4 space-y-4">
            {messages.map((msg, i) => (
              <div key={i} className={`flex gap-2.5 ${msg.role === "user" ? "justify-end" : "justify-start"}`}>
                {msg.role === "assistant" && (
                  <div className="w-7 h-7 rounded-full bg-primary flex items-center justify-center flex-shrink-0 mt-0.5">
                    <Bot size={13} className="text-primary-foreground" />
                  </div>
                )}
                <div className={`max-w-[82%] rounded-xl px-3.5 py-2.5 text-xs leading-relaxed whitespace-pre-line ${
                  msg.role === "user"
                    ? "bg-primary text-primary-foreground rounded-tr-sm"
                    : "bg-secondary text-secondary-foreground rounded-tl-sm border border-border"
                }`}>
                  {msg.content}
                </div>
              </div>
            ))}

            {typing && (
              <div className="flex gap-2.5 justify-start">
                <div className="w-7 h-7 rounded-full bg-primary flex items-center justify-center flex-shrink-0">
                  <Bot size={13} className="text-primary-foreground" />
                </div>
                <div className="bg-secondary border border-border rounded-xl rounded-tl-sm px-3.5 py-2.5">
                  <div className="flex gap-1 items-center h-4">
                    {[0, 1, 2].map(j => (
                      <div key={j} className="w-1.5 h-1.5 rounded-full bg-muted-foreground animate-bounce" style={{ animationDelay: `${j * 0.15}s` }} />
                    ))}
                  </div>
                </div>
              </div>
            )}
            <div ref={bottomRef} />
          </div>

          {messages.length === 1 && (
            <div className="flex gap-1.5 overflow-x-auto px-3 pb-3">
              {QUICK.map(q => (
                <button
                  key={q}
                  onClick={() => send(q)}
                  className="text-[11px] whitespace-nowrap px-2.5 py-1.5 rounded-full border border-border bg-background text-muted-foreground hover:text-foreground hover:border-primary/50 transition-all"
                >
                  {q}
                </button>
              ))}
            </div>
          )}

          <div className="border-t border-border p-3 bg-card">
            <form onSubmit={e => { e.preventDefault(); send(); }} className="flex gap-2">
              <input
                type="text"
                value={input}
                onChange={e => setInput(e.target.value)}
                placeholder="Ask me anything..."
                className="flex-1 min-w-0 px-3.5 py-2.5 rounded-lg border border-border bg-background text-foreground text-xs focus:outline-none focus:ring-2 focus:ring-primary/30 placeholder:text-muted-foreground"
              />
              <button
                type="submit"
                disabled={!input.trim() || typing}
                className="w-10 h-10 rounded-lg bg-primary text-primary-foreground flex items-center justify-center hover:opacity-90 disabled:opacity-40 disabled:cursor-not-allowed transition-opacity"
                aria-label="Send message"
              >
                <Send size={15} />
              </button>
            </form>
          </div>
        </motion.section>
      )}

      <button
        onClick={() => setOpen(value => !value)}
        className="relative w-14 h-14 rounded-full bg-primary text-primary-foreground shadow-lg shadow-primary/25 flex items-center justify-center hover:scale-105 active:scale-95 transition-transform"
        aria-label={open ? "Close AI chat assistant" : "Open AI chat assistant"}
        aria-expanded={open}
      >
        {open ? <X size={21} /> : <MessageCircle size={23} />}
        {!open && (
          <span className="absolute top-0.5 right-0.5 w-3 h-3 rounded-full bg-green-500 border-2 border-background" />
        )}
      </button>
    </div>
  );
}

// ── FOOTER ────────────────────────────────────────────────────────────────────

function Footer({ setPage }: { setPage: (p: Page) => void }) {
  return (
    <footer className="border-t border-border bg-card mt-auto">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-8">
        <div className="flex flex-col sm:flex-row items-center justify-between gap-4">
          <div>
            <div className="flex items-center justify-center sm:justify-start gap-2.5">
              <img
                src="/joseph-wambugu.jpg"
                alt=""
                className="h-7 w-7 rounded-full object-cover object-center ring-1 ring-primary/30"
              />
              <button onClick={() => setPage("home")} className="font-black text-foreground hover:text-primary transition-colors" style={{ fontFamily: "'Plus Jakarta Sans', sans-serif" }}>
                Joseph Wambugu
              </button>
              <span className="text-muted-foreground text-xs ml-1">DevOps · AI Automation · Cloud · IT Support</span>
            </div>
          </div>
          <div className="flex items-center gap-3">
            <a href="https://wa.me/254713333852" target="_blank" rel="noopener noreferrer" className="text-muted-foreground hover:text-green-600 transition-colors" aria-label="WhatsApp"><MessageCircle size={17} /></a>
            <a href="https://www.linkedin.com/in/joseph-wambugu/" target="_blank" rel="noopener noreferrer" className="text-muted-foreground hover:text-blue-600 transition-colors" aria-label="LinkedIn"><Linkedin size={17} /></a>
            <a href="https://github.com/WambuguJoseph-14" target="_blank" rel="noopener noreferrer" className="text-muted-foreground hover:text-foreground transition-colors" aria-label="GitHub"><Github size={17} /></a>
            <a href="mailto:wambugu.joseph14@gmail.com" className="text-muted-foreground hover:text-primary transition-colors" aria-label="Email"><Mail size={17} /></a>
          </div>
        </div>
        <div className="text-xs text-muted-foreground text-center mt-4">
          © 2025 Joseph Wambugu · Nairobi, Kenya · Open to remote opportunities worldwide
        </div>
      </div>
    </footer>
  );
}

// ── MAIN APP ──────────────────────────────────────────────────────────────────

export default function App() {
  const [page, setPage] = useState<Page>("home");
  const [dark, setDark] = useState<boolean>(() => {
    if (typeof window !== "undefined") {
      return window.matchMedia("(prefers-color-scheme: dark)").matches;
    }
    return false;
  });
  const [mobileOpen, setMobileOpen] = useState(false);

  useEffect(() => {
    if (dark) {
      document.documentElement.classList.add("dark");
    } else {
      document.documentElement.classList.remove("dark");
    }
  }, [dark]);

  useEffect(() => {
    window.scrollTo({ top: 0, behavior: "smooth" });
    setMobileOpen(false);
  }, [page]);

  return (
    <div className="min-h-screen bg-background text-foreground transition-colors duration-300 flex flex-col">
      <Navbar page={page} setPage={setPage} dark={dark} setDark={setDark} mobileOpen={mobileOpen} setMobileOpen={setMobileOpen} />
      <main className="flex-1">
        {page === "home" && <HomePage setPage={setPage} />}
        {page === "about" && <AboutPage />}
        {page === "skills" && <SkillsPage />}
        {page === "projects" && <ProjectsPage />}
        {page === "resume" && <ResumePage />}
        {page === "contact" && <ContactPage />}
      </main>
      <Footer setPage={setPage} />
      <FloatingChatAssistant />
    </div>
  );
}
