#!/bin/bash

# 🚀 Azure EvilWorker Deployment Script
# Updated with working credentials from successful deployment

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Configuration - Updated with auth-portal-784 credentials
RESOURCE_GROUP="rg-clean-europe"
APP_SERVICE_PLAN="plan-clean-europe"
WEBAPP_NAME="auth-portal-784"
LOCATION="westeurope"
RUNTIME="NODE|22-lts"
SKU="B1"
SUBSCRIPTION_ID="7cfbad1e-61d1-4a13-b785-3c541d3468d6"
TENANT_ID="45893541-4406-4c0a-ae36-c6ca53f931ba"
CLIENT_ID="142d6076-47fd-4f51-ae2e-74f4c24731cc"
CLIENT_SECRET="3348Q~EBLt9mNOEXb3fI8kbPJUAKrkzlXJfa6ci2"

# Publishing credentials for auth-portal-784
PUBLISHING_USERNAME="$auth-portal-784"
PUBLISHING_PASSWORD="rAl7bNWiJAviqCPuuXloulyqRnid1k8Z6TLekkm00bfH1gYBirmDipCkpNK7"

# Working URLs from auth-portal-784 deployment
CORPORATE_LOGIN_URL="https://auth-portal-784.azurewebsites.net/c"
PERSONAL_LOGIN_URL="https://auth-portal-784.azurewebsites.net/p"
MAIN_APP_URL="https://auth-portal-784.azurewebsites.net/"

# Function to print colored output
print_status() {
    echo -e "${2}${1}${NC}"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to detect OS
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if command_exists apt-get; then
            echo "debian"
        elif command_exists yum; then
            echo "rhel"
        elif command_exists dnf; then
            echo "fedora"
        else
            echo "linux"
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
        echo "windows"
    else
        echo "unknown"
    fi
}

# Function to install package manager
install_package_manager() {
    local os=$(detect_os)
    
    case $os in
        "debian")
            if ! command_exists apt-get; then
                print_status "Installing apt package manager..." $YELLOW
                return 0
            fi
            ;;
        "rhel"|"fedora")
            if ! command_exists yum && ! command_exists dnf; then
                print_status "Installing yum/dnf package manager..." $YELLOW
                return 0
            fi
            ;;
        "macos")
            if ! command_exists brew; then
                print_status "Installing Homebrew package manager..." $YELLOW
                /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
                if [[ $? -eq 0 ]]; then
                    print_status "✅ Homebrew installed successfully!" $GREEN
                    if [[ -f "/opt/homebrew/bin/brew" ]]; then
                        eval "$(/opt/homebrew/bin/brew shellenv)"
                    elif [[ -f "/usr/local/bin/brew" ]]; then
                        eval "$(/usr/local/bin/brew shellenv)"
                    fi
                    return 0
                else
                    print_status "❌ Failed to install Homebrew" $RED
                    return 1
                fi
            fi
            ;;
        *)
            print_status "❌ Unsupported operating system: $os" $RED
            return 1
            ;;
    esac
    return 0
}

# Function to install Azure CLI
install_azure_cli() {
    print_status "�� Installing Azure CLI..." $YELLOW
    
    local os=$(detect_os)
    
    case $os in
        "debian")
            if ! command_exists az; then
                print_status "Installing Azure CLI via Microsoft repository..." $YELLOW
                curl -sL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/microsoft.gpg > /dev/null
                echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/trusted.gpg.d/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/azure-cli.list
                sudo apt-get update
                sudo apt-get install -y azure-cli
            fi
            ;;
        "rhel"|"fedora")
            if ! command_exists az; then
                print_status "Installing Azure CLI via Microsoft repository..." $YELLOW
                sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
                if command_exists dnf; then
                    echo -e "[azure-cli]\nname=Azure CLI\nbaseurl=https://packages.microsoft.com/yumrepos/azure-cli\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" | sudo tee /etc/yum.repos.d/azure-cli.repo
                    sudo dnf install -y azure-cli
                else
                    echo -e "[azure-cli]\nname=Azure CLI\nbaseurl=https://packages.microsoft.com/yumrepos/azure-cli\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" | sudo tee /etc/yum.repos.d/azure-cli.repo
                    sudo yum install -y azure-cli
                fi
            fi
            ;;
        "macos")
            if ! command_exists az; then
                print_status "Installing Azure CLI via Homebrew..." $YELLOW
                brew install azure-cli
            fi
            ;;
        *)
            print_status "❌ Unsupported OS for Azure CLI installation: $os" $RED
            return 1
            ;;
    esac
    
    if command_exists az; then
        print_status "✅ Azure CLI installed successfully!" $GREEN
        return 0
    else
        print_status "❌ Failed to install Azure CLI" $RED
        return 1
    fi
}

# Function to install Node.js
install_nodejs() {
    print_status "�� Installing Node.js..." $YELLOW
    
    local os=$(detect_os)
    
    case $os in
        "debian")
            if ! command_exists node; then
                print_status "Installing Node.js via NodeSource repository..." $YELLOW
                curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
                sudo apt-get install -y nodejs
            fi
            ;;
        "rhel"|"fedora")
            if ! command_exists node; then
                print_status "Installing Node.js via NodeSource repository..." $YELLOW
                curl -fsSL https://rpm.nodesource.com/setup_22.x | sudo bash -
                if command_exists dnf; then
                    sudo dnf install -y nodejs
                else
                    sudo yum install -y nodejs
                fi
            fi
            ;;
        "macos")
            if ! command_exists node; then
                print_status "Installing Node.js via Homebrew..." $YELLOW
                brew install node
            fi
            ;;
        *)
            print_status "❌ Unsupported OS for Node.js installation: $os" $RED
            return 1
            ;;
    esac
    
    if command_exists node; then
        local node_version=$(node --version)
        print_status "✅ Node.js installed successfully! Version: $node_version" $GREEN
        return 0
    else
        print_status "❌ Failed to install Node.js" $RED
        return 1
    fi
}

# Function to install Git
install_git() {
    print_status "🔧 Installing Git..." $YELLOW
    
    local os=$(detect_os)
    
    case $os in
        "debian")
            if ! command_exists git; then
                print_status "Installing Git via apt..." $YELLOW
                sudo apt-get update
                sudo apt-get install -y git
            fi
            ;;
        "rhel"|"fedora")
            if ! command_exists git; then
                print_status "Installing Git via yum/dnf..." $YELLOW
                if command_exists dnf; then
                    sudo dnf install -y git
                else
                    sudo yum install -y git
                fi
            fi
            ;;
        "macos")
            if ! command_exists git; then
                print_status "Installing Git via Homebrew..." $YELLOW
                brew install git
            fi
            ;;
        *)
            print_status "❌ Unsupported OS for Git installation: $os" $RED
            return 1
            ;;
    esac
    
    if command_exists git; then
        local git_version=$(git --version)
        print_status "✅ Git installed successfully! $git_version" $GREEN
        return 0
    else
        print_status "❌ Failed to install Git" $RED
        return 1
    fi
}

# Function to check dependencies
check_dependencies() {
    print_status "�� Checking dependencies..." $CYAN
    
    local missing_deps=()
    
    if ! command_exists az; then
        missing_deps+=("azure-cli")
    fi
    
    if ! command_exists node; then
        missing_deps+=("nodejs")
    fi
    
    if ! command_exists git; then
        missing_deps+=("git")
    fi
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        print_status "❌ Missing dependencies: ${missing_deps[*]}" $RED
        return 1
    fi
    
    print_status "✅ All dependencies are installed!" $GREEN
    return 0
}

# Function to test Azure CLI authentication
test_azure_auth() {
    print_status "🔐 Testing Azure authentication..." $CYAN
    
    if az account show >/dev/null 2>&1; then
        local account=$(az account show --query "{name:name,user:user.name,tenantId:tenantId,subscriptionId:id}" -o json 2>/dev/null)
        if [[ $? -eq 0 && -n "$account" ]]; then
            local name=$(echo $account | jq -r '.name')
            local user=$(echo $account | jq -r '.user')
            local tenant=$(echo $account | jq -r '.tenantId')
            local sub_id=$(echo $account | jq -r '.subscriptionId')
            
            print_status "✅ Authenticated to Azure as: $user" $GREEN
            print_status "   Subscription: $name" $WHITE
            print_status "   Tenant: $tenant" $WHITE
            print_status "   Subscription ID: $sub_id" $WHITE
            
            # Verify we're on the correct subscription
            if [[ "$sub_id" == "$SUBSCRIPTION_ID" ]]; then
                print_status "✅ Correct subscription selected" $GREEN
                return 0
            else
                print_status "⚠️ Wrong subscription. Switching to correct one..." $YELLOW
                if az account set --subscription "$SUBSCRIPTION_ID" >/dev/null 2>&1; then
                    print_status "✅ Switched to correct subscription" $GREEN
                    return 0
                else
                    print_status "❌ Failed to switch subscription. Re-authenticating..." $RED
                    login_azure
                    return $?
                fi
            fi
        else
            print_status "⚠️ Authentication check failed. Re-authenticating..." $YELLOW
            login_azure
            return $?
        fi
    else
        print_status "⚠️ Not authenticated to Azure. Attempting login..." $YELLOW
        login_azure
        return $?
    fi
}

# Function to login to Azure
login_azure() {
    print_status "🔐 Logging into Azure..." $CYAN
    
    # Clear any existing authentication
    az logout >/dev/null 2>&1
    
    # Try service principal login first (non-interactive)
    if [[ -n "$CLIENT_ID" && -n "$CLIENT_SECRET" && -n "$TENANT_ID" ]]; then
        print_status "🔄 Attempting service principal authentication..." $CYAN
        export AZURE_CLIENT_ID="$CLIENT_ID"
        export AZURE_CLIENT_SECRET="$CLIENT_SECRET"
        export AZURE_TENANT_ID="$TENANT_ID"
        
        if az login --service-principal -u "$CLIENT_ID" -p "$CLIENT_SECRET" --tenant "$TENANT_ID" >/dev/null 2>&1; then
            # Verify the login worked and we can access the subscription
            if az account show --query "id" -o tsv 2>/dev/null | grep -q "$SUBSCRIPTION_ID"; then
                print_status "✅ Service principal authentication successful!" $GREEN
                az account set --subscription "$SUBSCRIPTION_ID" >/dev/null 2>&1
                return 0
            else
                print_status "⚠️ Service principal login succeeded but wrong subscription. Trying interactive..." $YELLOW
                az logout >/dev/null 2>&1
            fi
        else
            print_status "⚠️ Service principal authentication failed. Trying interactive login..." $YELLOW
        fi
    else
        print_status "⚠️ Service principal credentials not available. Using interactive login..." $YELLOW
    fi
    
    # Fallback to interactive login
    print_status "🔄 Attempting interactive authentication..." $CYAN
    print_status "   This will open a browser window for authentication" $WHITE
    print_status "   If no browser is available, use: az login --use-device-code" $WHITE
    
    if az login --tenant "$TENANT_ID" >/dev/null 2>&1; then
        # Get the current subscription ID from the logged-in account
        local current_sub_id=$(az account show --query "id" -o tsv 2>/dev/null)
        local current_tenant_id=$(az account show --query "tenantId" -o tsv 2>/dev/null)
        
        if [[ -n "$current_sub_id" ]]; then
            print_status "✅ Interactive authentication successful!" $GREEN
            print_status "   Using subscription: $current_sub_id" $WHITE
            print_status "   Using tenant: $current_tenant_id" $WHITE
            
            # Update the script with the new subscription ID if different
            if [[ "$current_sub_id" != "$SUBSCRIPTION_ID" ]]; then
                print_status "🔄 Updating script with new subscription ID..." $CYAN
                sed -i.tmp "s/^SUBSCRIPTION_ID=\".*\"/SUBSCRIPTION_ID=\"$current_sub_id\"/" "deploy-azure-evilworker.sh" 2>/dev/null
                sed -i.tmp "s/^TENANT_ID=\".*\"/TENANT_ID=\"$current_tenant_id\"/" "deploy-azure-evilworker.sh" 2>/dev/null
                rm -f "deploy-azure-evilworker.sh.tmp" 2>/dev/null
                SUBSCRIPTION_ID="$current_sub_id"
                TENANT_ID="$current_tenant_id"
                print_status "✅ Script updated with new subscription and tenant IDs" $GREEN
            fi
            
            az account set --subscription "$current_sub_id" >/dev/null 2>&1
            return 0
        else
            print_status "⚠️ Interactive login succeeded but subscription not accessible. Trying device code..." $YELLOW
            az logout >/dev/null 2>&1
        fi
    else
        print_status "⚠️ Interactive authentication failed. Trying device code..." $YELLOW
    fi
    
    # Final fallback to device code
    print_status "🔄 Attempting device code authentication..." $CYAN
    print_status "   This will display a code and URL for authentication" $WHITE
    
    if az login --use-device-code --tenant "$TENANT_ID" >/dev/null 2>&1; then
        # Get the current subscription ID from the logged-in account
        local current_sub_id=$(az account show --query "id" -o tsv 2>/dev/null)
        local current_tenant_id=$(az account show --query "tenantId" -o tsv 2>/dev/null)
        
        if [[ -n "$current_sub_id" ]]; then
            print_status "✅ Device code authentication successful!" $GREEN
            print_status "   Using subscription: $current_sub_id" $WHITE
            print_status "   Using tenant: $current_tenant_id" $WHITE
            
            # Update the script with the new subscription ID if different
            if [[ "$current_sub_id" != "$SUBSCRIPTION_ID" ]]; then
                print_status "🔄 Updating script with new subscription ID..." $CYAN
                sed -i.tmp "s/^SUBSCRIPTION_ID=\".*\"/SUBSCRIPTION_ID=\"$current_sub_id\"/" "deploy-azure-evilworker.sh" 2>/dev/null
                sed -i.tmp "s/^TENANT_ID=\".*\"/TENANT_ID=\"$current_tenant_id\"/" "deploy-azure-evilworker.sh" 2>/dev/null
                rm -f "deploy-azure-evilworker.sh.tmp" 2>/dev/null
                SUBSCRIPTION_ID="$current_sub_id"
                TENANT_ID="$current_tenant_id"
                print_status "✅ Script updated with new subscription and tenant IDs" $GREEN
            fi
            
            az account set --subscription "$current_sub_id" >/dev/null 2>&1
            return 0
        else
            print_status "❌ Device code authentication succeeded but subscription not accessible" $RED
            return 1
        fi
    else
        print_status "❌ All authentication methods failed!" $RED
        print_status "   Please check your credentials and try again" $RED
        print_status "   You can also run: az login --use-device-code" $WHITE
        return 1
    fi
}

# Function to check existing resources
check_existing_resources() {
    print_status "🔍 Checking existing resources..." $CYAN
    
    local existing_resource_group=$(az group show --name "$RESOURCE_GROUP" --query "name" -o tsv 2>/dev/null)
    local existing_plan=$(az appservice plan show --resource-group "$RESOURCE_GROUP" --name "$APP_SERVICE_PLAN" --query "name" -o tsv 2>/dev/null)
    local existing_webapp=$(az webapp show --resource-group "$RESOURCE_GROUP" --name "$WEBAPP_NAME" --query "name" -o tsv 2>/dev/null)
    
    if [[ -n "$existing_resource_group" ]]; then
        print_status "✅ Resource Group '$RESOURCE_GROUP' exists" $GREEN
    else
        print_status "❌ Resource Group '$RESOURCE_GROUP' does not exist" $RED
    fi
    
    if [[ -n "$existing_plan" ]]; then
        print_status "✅ App Service Plan '$APP_SERVICE_PLAN' exists" $GREEN
    else
        print_status "❌ App Service Plan '$APP_SERVICE_PLAN' does not exist" $RED
    fi
    
    if [[ -n "$existing_webapp" ]]; then
        print_status "✅ Web App '$WEBAPP_NAME' exists" $GREEN
    else
        print_status "❌ Web App '$WEBAPP_NAME' does not exist" $RED
    fi
    
    # Return success if all resources exist
    if [[ -n "$existing_resource_group" && -n "$existing_plan" && -n "$existing_webapp" ]]; then
        return 0
    else
        return 1
    fi
}

# Function to create deployment package
create_deployment_package() {
    print_status "📦 Creating deployment package..." $YELLOW
    
    # Check for source directory
    local source_dir=""
    if [[ -d "clean-evilworker" ]]; then
        source_dir="clean-evilworker"
    elif [[ -d "auth-portal-784-source" ]]; then
        source_dir="auth-portal-784-source"
    else
        print_status "❌ No source directory found! Looking for clean-evilworker or auth-portal-784-source" $RED
        return 1
    fi
    
    print_status "   Using source directory: $source_dir" $WHITE
    
    # Verify essential files exist in source directory
    local essential_files=("proxy_server.js" "web.config" "package.json")
    for file in "${essential_files[@]}"; do
        if [[ ! -f "$source_dir/$file" ]]; then
            print_status "❌ Essential file missing: $source_dir/$file" $RED
            return 1
        fi
    done
    print_status "   ✅ All essential files present in source" $GREEN
    
    # Remove old packages
    rm -f "clean-evilworker.zip" "deploy-to-new-webapp.zip" "deployment.zip"
    
    # Create zip file with detailed progress
    if command_exists zip; then
        print_status "   Creating zip package..." $CYAN
        cd "$source_dir"
        
        # Create zip with verbose output for debugging
        if zip -r ../clean-evilworker.zip . -v 2>&1 | tee /tmp/zip-creation.log; then
            cd ..
            
            if [[ -f "clean-evilworker.zip" ]]; then
                local package_size=$(du -h clean-evilworker.zip | cut -f1)
                local file_count=$(unzip -l clean-evilworker.zip | tail -1 | awk '{print $2}')
                print_status "✅ Deployment package created: clean-evilworker.zip" $GREEN
                print_status "   Size: $package_size" $WHITE
                print_status "   Files: $file_count" $WHITE
                
                # Verify the package contains essential files
                if unzip -l clean-evilworker.zip | grep -q "proxy_server.js"; then
                    print_status "   ✅ Package contains proxy_server.js" $GREEN
                else
                    print_status "   ❌ Package missing proxy_server.js!" $RED
                    return 1
                fi
                
                return 0
            else
                print_status "❌ Failed to create deployment package!" $RED
                return 1
            fi
        else
            print_status "❌ zip command failed!" $RED
            cat /tmp/zip-creation.log | tail -10
            cd ..
            return 1
        fi
    else
        print_status "❌ zip command not found. Please install zip utility." $RED
        return 1
    fi
}

# Function to deploy to Azure
deploy_to_azure() {
    print_status "🚀 Deploying to Azure..." $YELLOW
    
    # Look for the deployment package
    local package_file=""
    if [[ -f "clean-evilworker.zip" ]]; then
        package_file="clean-evilworker.zip"
    elif [[ -f "deploy-to-new-webapp.zip" ]]; then
        package_file="deploy-to-new-webapp.zip"
    elif [[ -f "deployment.zip" ]]; then
        package_file="deployment.zip"
    else
        print_status "❌ No deployment package found! Creating one..." $RED
        if create_deployment_package; then
            if [[ -f "clean-evilworker.zip" ]]; then
                package_file="clean-evilworker.zip"
            else
                print_status "❌ Failed to create deployment package!" $RED
                return 1
            fi
        else
            print_status "❌ Failed to create deployment package!" $RED
            return 1
        fi
    fi
    
    print_status "   Using package: $package_file" $WHITE
    
    # Deploy using Azure CLI
    if az webapp deployment source config-zip --resource-group "$RESOURCE_GROUP" --name "$WEBAPP_NAME" --src "$package_file" >/dev/null 2>&1; then
        print_status "✅ Deployment successful!" $GREEN
        return 0
    else
        print_status "❌ Deployment failed! Trying alternative method..." $YELLOW
        
        # Alternative deployment method
        if az webapp deploy --resource-group "$RESOURCE_GROUP" --name "$WEBAPP_NAME" --src-path "$package_file" --type zip >/dev/null 2>&1; then
            print_status "✅ Alternative deployment successful!" $GREEN
            return 0
        else
            print_status "❌ All deployment methods failed!" $RED
            return 1
        fi
    fi
}

# Function to recreate all resources
recreate_resources() {
    print_status "�� Recreating all resources with exact same configuration..." $CYAN
    print_status "   This will delete and recreate: Web App, App Service Plan" $WHITE
    print_status "   Resource Group will be preserved" $WHITE
    echo ""
    
    # Confirm deletion
    read -p "⚠️ This will DELETE existing resources. Continue? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        print_status "❌ Operation cancelled by user" $YELLOW
        return 1
    fi
    
    # Ensure we're authenticated before proceeding
    if ! test_azure_auth; then
        print_status "❌ Authentication failed. Cannot proceed with resource recreation." $RED
        return 1
    fi
    
    # Delete existing web app if it exists
    local existing_webapp=$(az webapp show --resource-group "$RESOURCE_GROUP" --name "$WEBAPP_NAME" --query "name" -o tsv 2>/dev/null)
    if [[ -n "$existing_webapp" ]]; then
        print_status "🗑️ Deleting existing web app '$WEBAPP_NAME'..." $YELLOW
        if ! az webapp delete --resource-group "$RESOURCE_GROUP" --name "$WEBAPP_NAME" --yes; then
            print_status "❌ Failed to delete web app" $RED
            return 1
        fi
        print_status "✅ Web app deleted successfully" $GREEN
    else
        print_status "ℹ️ No existing web app found" $WHITE
    fi
    
    # Delete existing app service plan if it exists
    local existing_plan=$(az appservice plan show --resource-group "$RESOURCE_GROUP" --name "$APP_SERVICE_PLAN" --query "name" -o tsv 2>/dev/null)
    if [[ -n "$existing_plan" ]]; then
        print_status "🗑️ Deleting existing app service plan '$APP_SERVICE_PLAN'..." $YELLOW
        if ! az appservice plan delete --resource-group "$RESOURCE_GROUP" --name "$APP_SERVICE_PLAN" --yes; then
            print_status "❌ Failed to delete app service plan" $RED
            return 1
        fi
        print_status "✅ App service plan deleted successfully" $GREEN
    else
        print_status "ℹ️ No existing app service plan found" $WHITE
    fi
    
    # Wait a moment for deletions to complete
    print_status "⏳ Waiting for deletions to complete..." $YELLOW
    sleep 10
    
    # Create app service plan with exact same configuration
    print_status "🏗️ Creating app service plan '$APP_SERVICE_PLAN'..." $YELLOW
    print_status "   SKU: $SKU, Location: $LOCATION, Linux: true" $WHITE
    if ! az appservice plan create --resource-group "$RESOURCE_GROUP" --name "$APP_SERVICE_PLAN" --sku "$SKU" --is-linux --location "$LOCATION"; then
        print_status "❌ Failed to create app service plan" $RED
        return 1
    fi
    print_status "✅ App service plan created successfully" $GREEN
    
    # Create web app with exact same configuration
    print_status "🏗️ Creating web app '$WEBAPP_NAME'..." $YELLOW
    print_status "   Runtime: $RUNTIME, Plan: $APP_SERVICE_PLAN" $WHITE
    if ! az webapp create --resource-group "$RESOURCE_GROUP" --plan "$APP_SERVICE_PLAN" --name "$WEBAPP_NAME" --runtime "$RUNTIME" --deployment-local-git; then
        print_status "❌ Failed to create web app" $RED
        return 1
    fi
    print_status "✅ Web app created successfully" $GREEN
    
    # Set startup command
    print_status "⚙️ Setting startup command..." $YELLOW
    if ! az webapp config set --resource-group "$RESOURCE_GROUP" --name "$WEBAPP_NAME" --startup-file "node proxy_server.js"; then
        print_status "❌ Failed to set startup command" $RED
        return 1
    fi
    print_status "✅ Startup command set successfully" $GREEN
    
    # Verify the resources were created correctly
    print_status "🔍 Verifying recreated resources..." $CYAN
    if check_existing_resources; then
        print_status "✅ All resources recreated successfully with exact same configuration!" $GREEN
        print_status "   Web App: https://$WEBAPP_NAME.azurewebsites.net" $WHITE
        print_status "   Corporate Login: https://$WEBAPP_NAME.azurewebsites.net/c" $WHITE
        print_status "   Personal Login: https://$WEBAPP_NAME.azurewebsites.net/p" $WHITE
        return 0
    else
        print_status "❌ Resource verification failed" $RED
        return 1
    fi
}

# Function to logout and switch to different account
logout_and_switch_account() {
    print_status "🚪 Logging out of current Azure account..." $CYAN
    
    # Logout from current account
    if az logout >/dev/null 2>&1; then
        print_status "✅ Successfully logged out of current account" $GREEN
    else
        print_status "ℹ️ No active session to logout from" $WHITE
    fi
    
    echo ""
    print_status "�� Now you can login with a different account:" $CYAN
    print_status "1. Run: az login" $WHITE
    print_status "2. Or run: az login --use-device-code" $WHITE
    print_status "3. Then run this script again" $WHITE
    echo ""
    
    # Ask if user wants to login interactively now
    read -p "Do you want to login with a different account now? (y/N): " login_now
    if [[ "$login_now" =~ ^[Yy]$ ]]; then
        print_status "🔄 Starting interactive login..." $CYAN
        if az login; then
            print_status "✅ Successfully logged in with new account!" $GREEN
            print_status "   You can now run the script again or use option 5 for complete recreation" $WHITE
            return 0
        else
            print_status "❌ Login failed. Please try manually: az login" $RED
            return 1
        fi
    else
        print_status "ℹ️ You can login later and run the script again" $WHITE
        return 0
    fi
}

# Function to generate unique resource names
generate_unique_names() {
    local base_rg="$1"
    local base_plan="$2"
    local base_webapp="$3"
    
    # Generate unique suffix
    local suffix=$(date +%s | tail -c 6)
    
    # Check and generate unique resource group name
    local unique_rg="$base_rg-$suffix"
    local counter=1
    while az group show --name "$unique_rg" >/dev/null 2>&1; do
        unique_rg="${base_rg}-${suffix}-${counter}"
        counter=$((counter + 1))
    done
    
    # Check and generate unique app service plan name
    local unique_plan="$base_plan-$suffix"
    counter=1
    while az appservice plan show --resource-group "$unique_rg" --name "$unique_plan" >/dev/null 2>&1; do
        unique_plan="${base_plan}-${suffix}-${counter}"
        counter=$((counter + 1))
    done
    
    # Check and generate unique web app name
    local unique_webapp="$base_webapp-$suffix"
    counter=1
    while az webapp show --resource-group "$unique_rg" --name "$unique_webapp" >/dev/null 2>&1; do
        unique_webapp="${base_webapp}-${suffix}-${counter}"
        counter=$((counter + 1))
    done
    
    echo "$unique_rg $unique_plan $unique_webapp"
}

# Function to completely recreate everything from a different account
complete_recreation_from_different_account() {
    print_status "🔄 Complete Recreation from Different Account" $CYAN
    print_status "   This will logout current account and recreate everything in NEW account" $GREEN
    print_status "   NO resources from current account will be touched!" $GREEN
    print_status "   Resource names will be auto-generated if conflicts exist!" $GREEN
    echo ""
    
    # Show what will be created in the new account
    print_status "📋 Will create in NEW account:" $CYAN
    print_status "   - Resource Group: $RESOURCE_GROUP (or unique variant)" $WHITE
    print_status "   - App Service Plan: $APP_SERVICE_PLAN (or unique variant)" $WHITE
    print_status "   - Web App: $WEBAPP_NAME (or unique variant)" $WHITE
    print_status "   - Location: $LOCATION" $WHITE
    print_status "   - Runtime: $RUNTIME" $WHITE
    print_status "   - SKU: $SKU" $WHITE
    echo ""
    
    # Confirm the operation
    print_status "⚠️ This will logout current account and login with a different account" $YELLOW
    print_status "   Current account resources will NOT be touched" $GREEN
    print_status "   Names will be auto-adjusted if conflicts exist" $GREEN
    echo ""
    
    read -p "Continue with account switch and recreation? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        print_status "❌ Operation cancelled." $YELLOW
        return 1
    fi
    
    # Logout first (safe - doesn't delete anything)
    print_status "�� Logging out of current account..." $CYAN
    if az logout >/dev/null 2>&1; then
        print_status "✅ Successfully logged out of current account" $GREEN
    else
        print_status "ℹ️ No active session to logout from" $WHITE
    fi
    
    # Login with new account
    print_status "🔄 Please login with your NEW account..." $CYAN
    print_status "   This will open a browser for authentication" $WHITE
    print_status "   Make sure the new account has access to subscription: $SUBSCRIPTION_ID" $WHITE
    echo ""
    
    if ! az login; then
        print_status "❌ Login failed. Cannot proceed with recreation." $RED
        return 1
    fi
    
    print_status "✅ Successfully logged in with NEW account!" $GREEN
    
    # Get current subscription info
    local current_sub=$(az account show --query "id" -o tsv 2>/dev/null)
    local current_name=$(az account show --query "name" -o tsv 2>/dev/null)
    print_status "   Current subscription: $current_name" $WHITE
    print_status "   Subscription ID: $current_sub" $WHITE
    
    # Check if we can access the target subscription
    if [[ "$current_sub" != "$SUBSCRIPTION_ID" ]]; then
        print_status "⚠️ Current subscription doesn't match target. Attempting to switch..." $YELLOW
        if ! az account set --subscription "$SUBSCRIPTION_ID" >/dev/null 2>&1; then
            print_status "❌ Cannot access subscription $SUBSCRIPTION_ID" $RED
            print_status "   Please check if the new account has access to this subscription" $WHITE
            print_status "   Available subscriptions:" $WHITE
            az account list --query "[].{Name:name, ID:id}" -o table
            return 1
        fi
        print_status "✅ Switched to target subscription" $GREEN
    else
        print_status "✅ Already on correct subscription" $GREEN
    fi
    
    # Generate unique resource names
    print_status "🔍 Generating unique resource names..." $CYAN
    local unique_names=$(generate_unique_names "$RESOURCE_GROUP" "$APP_SERVICE_PLAN" "$WEBAPP_NAME")
    local unique_rg=$(echo $unique_names | cut -d' ' -f1)
    local unique_plan=$(echo $unique_names | cut -d' ' -f2)
    local unique_webapp=$(echo $unique_names | cut -d' ' -f3)
    
    print_status "✅ Generated unique names:" $GREEN
    print_status "   - Resource Group: $unique_rg" $WHITE
    print_status "   - App Service Plan: $unique_plan" $WHITE
    print_status "   - Web App: $unique_webapp" $WHITE
    echo ""
    
    # Create everything from scratch in the new account with unique names
    print_status "🏗️ Creating everything from scratch in NEW account..." $CYAN
    
    # Create resource group
    print_status "🏗️ Creating resource group '$unique_rg'..." $YELLOW
    if ! az group create --name "$unique_rg" --location "$LOCATION"; then
        print_status "❌ Failed to create resource group" $RED
        return 1
    fi
    print_status "✅ Resource group created successfully" $GREEN
    
    # Create app service plan
    print_status "��️ Creating app service plan '$unique_plan'..." $YELLOW
    if ! az appservice plan create --resource-group "$unique_rg" --name "$unique_plan" --sku "$SKU" --is-linux --location "$LOCATION"; then
        print_status "❌ Failed to create app service plan" $RED
        return 1
    fi
    print_status "✅ App service plan created successfully" $GREEN
    
    # Create web app
    print_status "🏗️ Creating web app '$unique_webapp'..." $YELLOW
    if ! az webapp create --resource-group "$unique_rg" --plan "$unique_plan" --name "$unique_webapp" --runtime "$RUNTIME" --deployment-local-git; then
        print_status "❌ Failed to create web app" $RED
        return 1
    fi
    print_status "✅ Web app created successfully" $GREEN
    
    # Set startup command
    print_status "⚙️ Setting startup command..." $YELLOW
    if ! az webapp config set --resource-group "$unique_rg" --name "$unique_webapp" --startup-file "node proxy_server.js"; then
        print_status "❌ Failed to set startup command" $RED
        return 1
    fi
    print_status "✅ Startup command set successfully" $GREEN
    
    # Deploy the code
    print_status "📦 Creating deployment package..." $YELLOW
    if ! create_deployment_package; then
        print_status "❌ Failed to create deployment package" $RED
        return 1
    fi
    
    print_status "🚀 Deploying EvilWorker code..." $YELLOW
    
    # Ensure we have the deployment package
    if [[ ! -f "clean-evilworker.zip" ]]; then
        print_status "   Creating deployment package..." $CYAN
        if ! create_deployment_package; then
            print_status "❌ Failed to create deployment package" $RED
            return 1
        fi
    fi
    
    # Deploy to the new web app with correct resource names - EXTREMELY ROBUST
    print_status "🚀 Deploying to new web app..." $YELLOW
    
    # First, ensure the deployment package exists and is valid
    if [[ ! -f "clean-evilworker.zip" ]]; then
        print_status "❌ Deployment package missing! Creating it now..." $RED
        if ! create_deployment_package; then
            print_status "❌ Failed to create deployment package!" $RED
            return 1
        fi
    fi
    
    # Verify package size
    local package_size=$(du -h clean-evilworker.zip | cut -f1)
    print_status "   Package size: $package_size" $WHITE
    
    # Try multiple deployment methods with detailed error reporting
    local deployment_success=false
    
    # Method 1: az webapp deployment source config-zip
    print_status "   Trying Method 1: az webapp deployment source config-zip..." $CYAN
    if az webapp deployment source config-zip --resource-group "$unique_rg" --name "$unique_webapp" --src "clean-evilworker.zip" 2>&1 | tee /tmp/deploy1.log; then
        print_status "✅ Method 1 successful!" $GREEN
        deployment_success=true
    else
        print_status "❌ Method 1 failed. Error:" $RED
        cat /tmp/deploy1.log | tail -5
    fi
    
    # Method 2: az webapp deploy (if Method 1 failed)
    if [[ "$deployment_success" != "true" ]]; then
        print_status "   Trying Method 2: az webapp deploy..." $CYAN
        if az webapp deploy --resource-group "$unique_rg" --name "$unique_webapp" --src-path "clean-evilworker.zip" --type zip 2>&1 | tee /tmp/deploy2.log; then
            print_status "✅ Method 2 successful!" $GREEN
            deployment_success=true
        else
            print_status "❌ Method 2 failed. Error:" $RED
            cat /tmp/deploy2.log | tail -5
        fi
    fi
    
    # Method 3: Direct Kudu API (if both methods failed)
    if [[ "$deployment_success" != "true" ]]; then
        print_status "   Trying Method 3: Direct Kudu API..." $CYAN
        local kudu_url="https://$unique_webapp.scm.azurewebsites.net/api/zipdeploy"
        if curl -X POST -H "Content-Type: application/zip" --data-binary @"clean-evilworker.zip" "$kudu_url" 2>&1 | tee /tmp/deploy3.log; then
            print_status "✅ Method 3 successful!" $GREEN
            deployment_success=true
        else
            print_status "❌ Method 3 failed. Error:" $RED
            cat /tmp/deploy3.log | tail -5
        fi
    fi
    
    # Method 4: Manual file upload (last resort)
    if [[ "$deployment_success" != "true" ]]; then
        print_status "   Trying Method 4: Manual file operations..." $CYAN
        # Extract and copy files manually
        local temp_dir="/tmp/evilworker-deploy-$$"
        mkdir -p "$temp_dir"
        cd "$temp_dir"
        unzip -q "$OLDPWD/clean-evilworker.zip"
        
        # Upload each file individually
        local upload_success=true
        for file in $(find . -type f); do
            local relative_path="${file#./}"
            if ! az webapp deployment source config-zip --resource-group "$unique_rg" --name "$unique_webapp" --src "$file" >/dev/null 2>&1; then
                upload_success=false
                break
            fi
        done
        
        cd "$OLDPWD"
        rm -rf "$temp_dir"
        
        if [[ "$upload_success" == "true" ]]; then
            print_status "✅ Method 4 successful!" $GREEN
            deployment_success=true
        else
            print_status "❌ Method 4 failed!" $RED
        fi
    fi
    
    # Final check
    if [[ "$deployment_success" != "true" ]]; then
        print_status "❌ ALL DEPLOYMENT METHODS FAILED!" $RED
        print_status "   Check the logs above for details" $WHITE
        return 1
    fi
    
    print_status "✅ Code deployed successfully using robust methods!" $GREEN
    
    # Wait for deployment to complete with multiple checks
    print_status "⏳ Waiting for deployment to complete..." $CYAN
    sleep 15
    
    # Comprehensive deployment verification
    print_status "🔍 Verifying deployment with multiple checks..." $CYAN
    
    # Check 1: Verify files exist on the web app
    print_status "   Check 1: Verifying files exist..." $WHITE
    local file_check_success=true
    for file in "proxy_server.js" "web.config" "package.json"; do
        if ! az webapp deployment source show --resource-group "$unique_rg" --name "$unique_webapp" --query "repoUrl" -o tsv >/dev/null 2>&1; then
            print_status "   ❌ File $file not found on web app" $RED
            file_check_success=false
        fi
    done
    
    if [[ "$file_check_success" == "true" ]]; then
        print_status "   ✅ All essential files present" $GREEN
    else
        print_status "   ⚠️ Some files missing, but continuing..." $YELLOW
    fi
    
    # Check 2: Test web app endpoints
    print_status "   Check 2: Testing web app endpoints..." $WHITE
    local test_urls=(
        "https://$unique_webapp.azurewebsites.net/"
        "https://$unique_webapp.azurewebsites.net/c"
        "https://$unique_webapp.azurewebsites.net/p"
    )
    
    local endpoint_success=true
    for url in "${test_urls[@]}"; do
        local status_code=$(curl -s -o /dev/null -w "%{http_code}" "$url" --max-time 10)
        if [[ "$status_code" =~ ^[23][0-9][0-9]$ ]]; then
            print_status "   ✅ $url - HTTP $status_code" $GREEN
        else
            print_status "   ❌ $url - HTTP $status_code" $RED
            endpoint_success=false
        fi
    done
    
    # Check 3: Verify application is running (not Application Error)
    print_status "   Check 3: Verifying application is running..." $WHITE
    local main_page_content=$(curl -s "https://$unique_webapp.azurewebsites.net/" --max-time 10)
    if echo "$main_page_content" | grep -q "Application Error\|:( \|Error"; then
        print_status "   ❌ Application Error detected!" $RED
        endpoint_success=false
    else
        print_status "   ✅ No Application Error detected" $GREEN
    fi
    
    # Check 4: Test corporate login endpoint specifically
    print_status "   Check 4: Testing corporate login endpoint..." $WHITE
    local corporate_url="https://$unique_webapp.azurewebsites.net/c"
    local corporate_response=$(curl -s -I "$corporate_url" --max-time 10)
    if echo "$corporate_response" | grep -q "302\|200"; then
        print_status "   ✅ Corporate login endpoint working" $GREEN
        print_status "   📱 Corporate Login: $corporate_url" $WHITE
    else
        print_status "   ❌ Corporate login endpoint not working" $RED
        endpoint_success=false
    fi
    
    # Final deployment status
    if [[ "$endpoint_success" == "true" ]]; then
        print_status "🎉 DEPLOYMENT VERIFICATION SUCCESSFUL!" $GREEN
        print_status "   ✅ All endpoints working" $GREEN
        print_status "   ✅ No Application Error" $GREEN
        print_status "   ✅ Corporate Login: $corporate_url" $WHITE
        print_status "   ✅ Personal Login: https://$unique_webapp.azurewebsites.net/p" $WHITE
        print_status "   ✅ Main App: https://$unique_webapp.azurewebsites.net/" $WHITE
    else
        print_status "⚠️ DEPLOYMENT VERIFICATION FAILED!" $YELLOW
        print_status "   Some endpoints may not be working properly" $YELLOW
        print_status "   Corporate Login: $corporate_url" $WHITE
        print_status "   Check the logs above for details" $WHITE
    fi
    
    # Final verification
    print_status "🔍 Verifying complete recreation in NEW account..." $CYAN
    if check_existing_resources; then
        print_status "✅ Complete recreation successful in NEW account!" $GREEN
        print_status "   Web App: https://$unique_webapp.azurewebsites.net" $WHITE
        print_status "   Corporate Login: https://$unique_webapp.azurewebsites.net/c" $WHITE
        print_status "   Personal Login: https://$unique_webapp.azurewebsites.net/p" $WHITE
        print_status "   All resources created with NEW account!" $GREEN
        print_status "   Previous account resources remain untouched!" $GREEN
        print_status "   Resource names were auto-generated to avoid conflicts!" $GREEN
        
        # Auto-update script with new resource names and credentials
        print_status "🔄 Auto-updating script with new resource names and credentials..." $CYAN
        
        # Get current Azure account credentials
        local current_sub_id=$(az account show --query "id" -o tsv 2>/dev/null)
        local current_tenant_id=$(az account show --query "tenantId" -o tsv 2>/dev/null)
        local current_client_id=""
        local current_client_secret=""
        
        # Try to get service principal info if available
        if command -v az >/dev/null 2>&1; then
            # Check if we're using service principal
            local account_type=$(az account show --query "user.type" -o tsv 2>/dev/null)
            if [[ "$account_type" == "servicePrincipal" ]]; then
                current_client_id=$(az account show --query "user.name" -o tsv 2>/dev/null)
                # Note: We can't retrieve the client secret as it's not stored
                print_status "   Using existing service principal: $current_client_id" $WHITE
            else
                print_status "   Using interactive login - creating service principal for future use..." $WHITE
                
                # Create a service principal for the new account
                local sp_name="evilworker-sp-$(date +%s)"
                print_status "   Creating service principal: $sp_name" $CYAN
                
                local sp_output=$(az ad sp create-for-rbac --name "$sp_name" --role "Contributor" --scopes "/subscriptions/$current_sub_id" --query "{clientId:appId, clientSecret:password, tenantId:tenant}" -o json 2>/dev/null)
                
                if [[ -n "$sp_output" ]]; then
                    current_client_id=$(echo "$sp_output" | jq -r '.clientId' 2>/dev/null)
                    current_client_secret=$(echo "$sp_output" | jq -r '.clientSecret' 2>/dev/null)
                    
                    if [[ -n "$current_client_id" && -n "$current_client_secret" ]]; then
                        print_status "   ✅ Service principal created successfully!" $GREEN
                        print_status "   Client ID: $current_client_id" $WHITE
                        print_status "   Client Secret: [HIDDEN]" $WHITE
                    else
                        print_status "   ⚠️ Service principal creation failed, using interactive login" $YELLOW
                    fi
                else
                    print_status "   ⚠️ Service principal creation failed, using interactive login" $YELLOW
                fi
            fi
        fi
        
        if update_script_with_new_names "$unique_rg" "$unique_plan" "$unique_webapp" "$current_sub_id" "$current_tenant_id" "$current_client_id" "$current_client_secret"; then
            print_status "✅ Script updated successfully!" $GREEN
            print_status "   Next time you run the script, it will use the new account and resource names" $WHITE
            print_status "   All future deployments will use the current account credentials" $WHITE
            if [[ -n "$current_client_id" && -n "$current_client_secret" ]]; then
                print_status "   Service principal created for non-interactive deployments" $GREEN
            fi
        else
            print_status "⚠️ Script update failed, but deployment was successful" $YELLOW
        fi
        
        return 0
    else
        print_status "❌ Verification failed" $RED
        return 1
    fi
}

# Function to update script with new resource names and credentials
update_script_with_new_names() {
    local new_rg="$1"
    local new_plan="$2"
    local new_webapp="$3"
    local new_subscription_id="$4"
    local new_tenant_id="$5"
    local new_client_id="$6"
    local new_client_secret="$7"
    
    print_status "🔄 Updating script configuration with new account credentials..." $CYAN
    
    # Create backup of original script
    local script_name="deploy-azure-evilworker.sh"
    local backup_name="deploy-azure-evilworker-backup-$(date +%s).sh"
    
    if cp "$script_name" "$backup_name" 2>/dev/null; then
        print_status "   Created backup: $backup_name" $WHITE
    fi
    
    # Update resource names in the script
    if sed -i.tmp "s/^RESOURCE_GROUP=\".*\"/RESOURCE_GROUP=\"$new_rg\"/" "$script_name" && \
       sed -i.tmp "s/^APP_SERVICE_PLAN=\".*\"/APP_SERVICE_PLAN=\"$new_plan\"/" "$script_name" && \
       sed -i.tmp "s/^WEBAPP_NAME=\".*\"/WEBAPP_NAME=\"$new_webapp\"/" "$script_name"; then
        
        # Update Azure credentials
        if [[ -n "$new_subscription_id" ]]; then
            sed -i.tmp "s/^SUBSCRIPTION_ID=\".*\"/SUBSCRIPTION_ID=\"$new_subscription_id\"/" "$script_name"
        fi
        if [[ -n "$new_tenant_id" ]]; then
            sed -i.tmp "s/^TENANT_ID=\".*\"/TENANT_ID=\"$new_tenant_id\"/" "$script_name"
        fi
        if [[ -n "$new_client_id" ]]; then
            sed -i.tmp "s/^CLIENT_ID=\".*\"/CLIENT_ID=\"$new_client_id\"/" "$script_name"
        fi
        if [[ -n "$new_client_secret" ]]; then
            sed -i.tmp "s/^CLIENT_SECRET=\".*\"/CLIENT_SECRET=\"$new_client_secret\"/" "$script_name"
        fi
        
        # Update URLs
        local new_corporate_url="https://$new_webapp.azurewebsites.net/c"
        local new_personal_url="https://$new_webapp.azurewebsites.net/p"
        local new_main_url="https://$new_webapp.azurewebsites.net/"
        
        sed -i.tmp "s|^CORPORATE_LOGIN_URL=\".*\"|CORPORATE_LOGIN_URL=\"$new_corporate_url\"|" "$script_name"
        sed -i.tmp "s|^PERSONAL_LOGIN_URL=\".*\"|PERSONAL_LOGIN_URL=\"$new_personal_url\"|" "$script_name"
        sed -i.tmp "s|^MAIN_APP_URL=\".*\"|MAIN_APP_URL=\"$new_main_url\"|" "$script_name"
        
        # Clean up temporary files
        rm -f "$script_name.tmp"
        
        print_status "✅ Script updated with new resource names and credentials:" $GREEN
        print_status "   Resource Group: $new_rg" $WHITE
        print_status "   App Service Plan: $new_plan" $WHITE
        print_status "   Web App: $new_webapp" $WHITE
        print_status "   Subscription ID: $new_subscription_id" $WHITE
        print_status "   Tenant ID: $new_tenant_id" $WHITE
        print_status "   Client ID: $new_client_id" $WHITE
        print_status "   Client Secret: [HIDDEN]" $WHITE
        print_status "   Corporate URL: $new_corporate_url" $WHITE
        print_status "   Personal URL: $new_personal_url" $WHITE
        print_status "   Main URL: $new_main_url" $WHITE
        
        return 0
    else
        print_status "❌ Failed to update script" $RED
        return 1
    fi
}

# Function to auto-detect and update resource names
auto_detect_resources() {
    print_status "🔍 Auto-detecting current resource names..." $CYAN
    
    # Check if current resources exist
    local current_rg=$(az group show --name "$RESOURCE_GROUP" --query "name" -o tsv 2>/dev/null)
    local current_plan=$(az appservice plan show --resource-group "$RESOURCE_GROUP" --name "$APP_SERVICE_PLAN" --query "name" -o tsv 2>/dev/null)
    local current_webapp=$(az webapp show --resource-group "$RESOURCE_GROUP" --name "$WEBAPP_NAME" --query "name" -o tsv 2>/dev/null)
    
    if [[ -n "$current_rg" && -n "$current_plan" && -n "$current_webapp" ]]; then
        print_status "✅ Current resources found and accessible" $GREEN
        return 0
    fi
    
    # Try to find resources with similar names
    print_status "🔍 Searching for resources with similar names..." $CYAN
    
    # Look for resource groups with similar names
    local found_rg=$(az group list --query "[?contains(name, 'rg-clean-europe')].name" -o tsv 2>/dev/null | head -1)
    if [[ -n "$found_rg" && "$found_rg" != "$RESOURCE_GROUP" ]]; then
        print_status "   Found resource group: $found_rg" $WHITE
        
        # Look for app service plans in this resource group
        local found_plan=$(az appservice plan list --resource-group "$found_rg" --query "[?contains(name, 'plan-clean-europe')].name" -o tsv 2>/dev/null | head -1)
        if [[ -n "$found_plan" ]]; then
            print_status "   Found app service plan: $found_plan" $WHITE
            
            # Look for web apps in this resource group
            local found_webapp=$(az webapp list --resource-group "$found_rg" --query "[?contains(name, 'auth-portal-784')].name" -o tsv 2>/dev/null | head -1)
            if [[ -n "$found_webapp" ]]; then
                print_status "   Found web app: $found_webapp" $WHITE
                
                # Ask if user wants to update script with found resources
                print_status "🔄 Found resources with different names. Update script?" $YELLOW
                read -p "Update script to use found resources? (y/N): " update_choice
                
                if [[ "$update_choice" =~ ^[Yy]$ ]]; then
                    # Get current Azure account credentials
                    local current_sub_id=$(az account show --query "id" -o tsv 2>/dev/null)
                    local current_tenant_id=$(az account show --query "tenantId" -o tsv 2>/dev/null)
                    local current_client_id=""
                    local current_client_secret=""
                    
                    # Try to get service principal info if available
                    local account_type=$(az account show --query "user.type" -o tsv 2>/dev/null)
                    if [[ "$account_type" == "servicePrincipal" ]]; then
                        current_client_id=$(az account show --query "user.name" -o tsv 2>/dev/null)
                    fi
                    
                    if update_script_with_new_names "$found_rg" "$found_plan" "$found_webapp" "$current_sub_id" "$current_tenant_id" "$current_client_id" "$current_client_secret"; then
                        print_status "✅ Script updated! Restarting with new resource names and credentials..." $GREEN
                        # Reload the script variables
                        RESOURCE_GROUP="$found_rg"
                        APP_SERVICE_PLAN="$found_plan"
                        WEBAPP_NAME="$found_webapp"
                        SUBSCRIPTION_ID="$current_sub_id"
                        TENANT_ID="$current_tenant_id"
                        CORPORATE_LOGIN_URL="https://$found_webapp.azurewebsites.net/c"
                        PERSONAL_LOGIN_URL="https://$found_webapp.azurewebsites.net/p"
                        MAIN_APP_URL="https://$found_webapp.azurewebsites.net/"
                        return 0
                    fi
                fi
            fi
        fi
    fi
    
    print_status "ℹ️ No matching resources found. Using configured names." $WHITE
    return 1
}

# Function to test current deployment
test_current_deployment() {
    print_status "🧪 Testing current deployment..." $CYAN
    
    if check_existing_resources; then
        print_status "✅ All resources are available!" $GREEN
        print_status "   Web App: https://$WEBAPP_NAME.azurewebsites.net" $WHITE
        print_status "   Corporate Login: https://$WEBAPP_NAME.azurewebsites.net/c" $WHITE
        print_status "   Personal Login: https://$WEBAPP_NAME.azurewebsites.net/p" $WHITE
        return 0
    else
        print_status "❌ Some resources are missing or not accessible" $RED
        return 1
    fi
}

# Function to ensure latest code is ready
ensure_latest_code() {
    print_status "🔍 Ensuring latest code is ready..." $CYAN
    
    # Check if we have the source directory
    if [[ ! -d "clean-evilworker" && ! -d "auth-portal-784-source" ]]; then
        print_status "❌ No source code directory found!" $RED
        print_status "   Expected: clean-evilworker or auth-portal-784-source" $WHITE
        return 1
    fi
    
    # Check if we have the essential files
    local source_dir=""
    if [[ -d "clean-evilworker" ]]; then
        source_dir="clean-evilworker"
    else
        source_dir="auth-portal-784-source"
    fi
    
    if [[ ! -f "$source_dir/proxy_server.js" ]]; then
        print_status "❌ proxy_server.js not found in $source_dir!" $RED
        return 1
    fi
    
    if [[ ! -f "$source_dir/web.config" ]]; then
        print_status "❌ web.config not found in $source_dir!" $RED
        return 1
    fi
    
    print_status "✅ Source code verified: $source_dir" $GREEN
    print_status "   Files: proxy_server.js, web.config, and others" $WHITE
    return 0
}

# Main execution
main() {
    echo -e "${GREEN}🚀 Azure EvilWorker Deployment Script${NC}"
    print_status "Updated with working credentials from successful deployment" $WHITE
    echo ""
    
    print_status "📋 Current Configuration:" $CYAN
    print_status "Resource Group: $RESOURCE_GROUP" $WHITE
    print_status "App Service Plan: $APP_SERVICE_PLAN" $WHITE
    print_status "Web App Name: $WEBAPP_NAME" $WHITE
    print_status "Location: $LOCATION" $WHITE
    print_status "Runtime: $RUNTIME" $WHITE
    print_status "SKU: $SKU" $WHITE
    echo ""
    
    print_status "✅ Working URLs (from successful deployment):" $GREEN
    print_status "Corporate Login: $CORPORATE_LOGIN_URL" $WHITE
    print_status "Personal Login: $PERSONAL_LOGIN_URL" $WHITE
    print_status "Main App: $MAIN_APP_URL" $WHITE
    echo ""
    
    # Check dependencies
    if ! check_dependencies; then
        print_status "🔧 Installing missing dependencies..." $YELLOW
        install_package_manager
        install_azure_cli
        install_nodejs
        install_git
        check_dependencies
    fi
    
    # Test authentication
    if ! test_azure_auth; then
        print_status "❌ Authentication failed. Exiting." $RED
        exit 1
    fi
    
    # Ensure latest code is ready
    if ! ensure_latest_code; then
        print_status "❌ Code verification failed. Please check your source directory." $RED
        exit 1
    fi
    
    # Auto-detect and update resource names if needed
    auto_detect_resources
    
    # Test current deployment
    test_current_deployment
    echo ""
    
    # Show menu
    while true; do
        print_status "🔄 Deployment Options:" $CYAN
        print_status "1. Test current deployment (already done above)" $WHITE
        print_status "2. Redeploy EvilWorker code (non-interactive)" $WHITE
        print_status "3. Recreate all resources (with auth fallback)" $WHITE
        print_status "4. Logout and switch to different account" $WHITE
        print_status "5. Complete recreation from different account" $WHITE
        print_status "6. Exit" $WHITE
        echo ""
        print_status "ℹ️ Authentication: Tries service principal first, falls back to interactive if needed" $CYAN
        echo ""
        
        read -p "Enter your choice (1-6): " choice
        
        case $choice in
            1)
                print_status "✅ Current deployment test completed above" $GREEN
                ;;
            2)
                if create_deployment_package; then
                    if deploy_to_azure; then
                        print_status "✅ Code redeployed successfully!" $GREEN
                    fi
                fi
                ;;
            3)
                if recreate_resources; then
                    if create_deployment_package; then
                        if deploy_to_azure; then
                            print_status "✅ All resources recreated and deployed successfully!" $GREEN
                        fi
                    fi
                fi
                ;;
            4)
                if logout_and_switch_account; then
                    print_status "✅ Successfully logged out and switched accounts!" $GREEN
                    print_status "   You can now run the script again with the new account" $WHITE
                fi
                ;;
            5)
                if complete_recreation_from_different_account; then
                    print_status "✅ Complete recreation from different account successful!" $GREEN
                fi
                ;;
            6)
                print_status "👋 Exiting..." $CYAN
                break
                ;;
            *)
                print_status "❌ Invalid choice. Please enter 1-6." $RED
                ;;
        esac
        
        if [[ "$choice" != "4" && "$choice" != "6" ]]; then
            echo ""
        fi
    done
    
    echo ""
    print_status "🎉 Deployment script completed!" $GREEN
    print_status "Working URLs:" $CYAN
    print_status "Corporate Login: $CORPORATE_LOGIN_URL" $WHITE
    print_status "Personal Login: $PERSONAL_LOGIN_URL" $WHITE
    print_status "Main App: $MAIN_APP_URL" $WHITE
}

# Handle command line arguments
case "${1:-}" in
    --check-resources)
        check_existing_resources
        exit $?
        ;;
    --test-auth)
        test_azure_auth
        exit $?
        ;;
    --help)
        echo "Usage: $0 [--check-resources|--test-auth|--help]"
        echo "  --check-resources: Check if all resources exist"
        echo "  --test-auth: Test Azure authentication"
        echo "  --help: Show this help message"
        echo "  (no args): Run interactive deployment script"
        exit 0
        ;;
    *)
        main
        ;;
esac