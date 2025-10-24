# Publishing Ruby Gems to PNNL Artifactory

**Last Up2. **Download and set up the credentials file:**
   ```bash
   mkdir -p ~/.gem
   curl -uUSERNAME:API_TOKEN \
     https://artifactory.pnnl.gov/artifactory/api/gems/rubygems/api/v1/api_key.yaml > ~/.gem/credentials
   chmod 600 ~/.gem/credentials
   ```

3. **Verify credentials file:**
   ```bash
   cat ~/.gem/credentials
   # Should show:
   # ---
   # :rubygems_api_key: Basic [ENCODED_API_KEY_HERE]
   ```r 24, 2025  
**Applicable to:** building_sync_rails gem and other PNNL Ruby gems

This guide provides detailed instructions for publishing Ruby gems to PNNL's internal Artifactory instance.

## Overview

PNNL Artifactory serves as the internal repository for Ruby gems, providing:
- Centralized gem distribution within PNNL network
- Version control and dependency management
- Security scanning and approval workflows
- Backup and availability for internal projects

## Prerequisites

### 1. PNNL Network Access
- Must be connected to PNNL network (VPN or on-site)
- Access to https://artifactory.pnnl.gov/

### 2. Artifactory Account
- PNNL Artifactory account with appropriate permissions
- API token for authentication (recommended over password)

### 3. Ruby Development Environment
- Ruby installed (version 2.7+ recommended)
- Bundler gem installed
- Access to gem source code

## Authentication Setup

### Method 1: Generate API Token (Recommended)

1. **Login to Artifactory Web Interface:**
   ```
   https://artifactory.pnnl.gov/
   ```

2. **Generate API Token:**
   - Click on your username (top-right corner)
   - Select "Edit Profile"
   - Navigate to "Authentication Settings"
   - Click "Generate" next to "API Key"
   - Copy the generated token (format: `[LONG_BASE64_ENCODED_TOKEN]`)

### Method 2: Configure Gem Credentials

1. **Set up gem sources:**
   ```bash
   gem source -a https://USERNAME:API_TOKEN@artifactory.pnnl.gov/artifactory/api/gems/rubygems/
   ```

2. **Create credentials file:**
   ```bash
   mkdir -p ~/.gem
   curl -uUSERNAME:API_TOKEN \
     https://artifactory.pnnl.gov/artifactory/api/gems/rubygems/api/v1/api_key.yaml > ~/.gem/credentials
   chmod 600 ~/.gem/credentials
   ```

3. **Verify credentials file:**
   ```bash
   cat ~/.gem/credentials
   # Should show:
   # ---
   # :rubygems_api_key: Basic bW9rZTc0OTpjbVZtZEd0dU9qQXhPakUzT1RJNE56STVPVGs2Um0xMFl6WjRhRGQ2UVVsWVFYcG9SSGR0YlVkYVdERkJOa0pN
   ```

## Publishing Methods

### Method 1: Direct Upload with curl (Recommended)

This method bypasses potential gem push API issues and works reliably.

1. **Build the gem:**
   ```bash
   cd /path/to/your/gem
   gem build your_gem.gemspec
   ```

2. **Upload to Artifactory:**
   ```bash
   curl -uUSERNAME:API_TOKEN \
     -T your_gem-VERSION.gem \
     "https://artifactory.pnnl.gov/artifactory/rubygems/gems/your_gem-VERSION.gem"
   ```

3. **Verify successful upload:**
   The response should look like:
   ```json
   {
     "repo" : "gems-pnnl",
     "path" : "/gems/your_gem-VERSION.gem",
     "created" : "2025-10-24T20:21:16.616Z",
     "createdBy" : "USERNAME",
     "downloadUri" : "https://artifactory.pnnl.gov/artifactory/gems-pnnl/gems/your_gem-VERSION.gem",
     "mimeType" : "application/x-rubygems",
     "size" : "311808",
     "checksums" : {
       "sha1" : "[SHA1_CHECKSUM]",
       "md5" : "[MD5_CHECKSUM]", 
       "sha256" : "[SHA256_CHECKSUM]"
     }
   }
   ```

### Method 2: Using gem push (Alternative)

If the gem push method works with your Artifactory configuration:

1. **Configure gem host:**
   ```bash
   gem push your_gem-VERSION.gem --host https://artifactory.pnnl.gov/artifactory/api/gems/rubygems/
   ```

**Note:** This method may fail with "Method Not Allowed" errors depending on Artifactory configuration.

### Method 3: Web Interface Upload

1. **Navigate to Artifactory Web Interface:**
   ```
   https://artifactory.pnnl.gov/
   ```

2. **Navigate to Repository:**
   - Sidebar: "Artifactory" > "Artifacts"
   - Content pane: "gems-pnnl" > "gems"

3. **Deploy Gem:**
   - Click "Deploy" (top-right of content pane)
   - Fill out deployment form:
     - **Target Repository:** `gems-pnnl`
     - **Single:** Select your `.gem` file
     - **Target Path:** `gems/your_gem-VERSION.gem`
   - Click "Deploy"

## Repository Configuration

### Available Repositories

- **gems-pnnl:** Main production repository for PNNL gems
- **rubygems:** Mirror of public RubyGems.org (read-only)
- **gems-local:** Local development repository (if configured)

### Repository Paths

- **Web Interface:** `https://artifactory.pnnl.gov/artifactory/gems-pnnl/`
- **API Endpoint:** `https://artifactory.pnnl.gov/artifactory/api/gems/rubygems/`
- **Direct Upload:** `https://artifactory.pnnl.gov/artifactory/rubygems/gems/`

## Consuming Published Gems

### Method 1: Global Source Configuration

```bash
gem source -a https://artifactory.pnnl.gov/artifactory/api/gems/gems-pnnl/
gem install your_gem_name
```

### Method 2: Gemfile Configuration

```ruby
# In your Gemfile
source 'https://artifactory.pnnl.gov/artifactory/api/gems/gems-pnnl/' do
  gem 'building_sync_rails', '~> 0.1.2'
  gem 'other_pnnl_gem', '~> 1.0.0'
end

# Or configure globally and use normally
source 'https://artifactory.pnnl.gov/artifactory/api/gems/gems-pnnl/'
gem 'building_sync_rails', '~> 0.1.2'
```

### Method 3: Bundle Configuration

```bash
bundle config gems.artifactory.pnnl.gov USERNAME:API_TOKEN
bundle install
```

## Troubleshooting

### Common Issues and Solutions

#### 1. Authentication Failures

**Error:** `401 Unauthorized`

**Solutions:**
- Verify username and API token are correct
- Check token hasn't expired
- Ensure you have write permissions to gems-pnnl repository
- Try regenerating API token

#### 2. Network Connectivity Issues

**Error:** `Connection refused` or `Timeout`

**Solutions:**
- Verify you're connected to PNNL network (VPN or on-site)
- Check firewall settings
- Test connectivity: `curl -I https://artifactory.pnnl.gov/`

#### 3. Method Not Allowed (405 Error)

**Error:** `Method Not Allowed` when using `gem push`

**Solutions:**
- Use curl upload method instead
- Check API endpoint URL is correct
- Verify repository supports gem push API

#### 4. File Already Exists

**Error:** `Conflict` or `File already exists`

**Solutions:**
- Increment gem version number
- Delete existing version (if you have permissions)
- Use `--force` flag (not recommended for production)

#### 5. Gem Not Found After Upload

**Possible Causes:**
- Repository indexing delay (wait 5-10 minutes)
- Incorrect repository path in source configuration
- Gem uploaded to wrong repository

**Solutions:**
- Wait for repository to reindex
- Check gem exists in web interface
- Verify source URLs are correct

### Debugging Commands

```bash
# Test authentication
curl -uUSERNAME:API_TOKEN https://artifactory.pnnl.gov/artifactory/api/system/ping

# List gem sources
gem source --list

# Check gem installation with verbose output
gem install your_gem_name -V

# Test repository connectivity
curl -I https://artifactory.pnnl.gov/artifactory/api/gems/gems-pnnl/

# Check uploaded gem
curl -uUSERNAME:API_TOKEN \
  "https://artifactory.pnnl.gov/artifactory/api/gems/gems-pnnl/gems/your_gem_name"
```

## Security Considerations

### API Token Management
- Store API tokens securely (use environment variables or credential managers)
- Don't commit tokens to version control
- Rotate tokens regularly
- Use least-privilege access (only necessary repositories)

### Gem Signing (Optional)
```bash
# Sign your gem (if certificates are configured)
gem build --sign your_gem.gemspec
```

### Dependency Scanning
- PNNL Artifactory may perform automatic security scanning
- Review security reports in web interface
- Update vulnerable dependencies promptly

## Automation Scripts

### Bash Script for Publishing

```bash
#!/bin/bash
# publish_gem.sh

set -e

GEM_NAME="building_sync_rails"
USERNAME="${ARTIFACTORY_USERNAME}"
API_TOKEN="${ARTIFACTORY_API_TOKEN}"

if [ -z "$USERNAME" ] || [ -z "$API_TOKEN" ]; then
    echo "Error: Set ARTIFACTORY_USERNAME and ARTIFACTORY_API_TOKEN environment variables"
    exit 1
fi

# Build gem
echo "Building gem..."
gem build ${GEM_NAME}.gemspec

# Get version from gemspec
VERSION=$(ruby -e "spec = Gem::Specification::load('${GEM_NAME}.gemspec'); puts spec.version")

# Upload to Artifactory
echo "Uploading ${GEM_NAME}-${VERSION}.gem to PNNL Artifactory..."
curl -u${USERNAME}:${API_TOKEN} \
  -T ${GEM_NAME}-${VERSION}.gem \
  "https://artifactory.pnnl.gov/artifactory/rubygems/gems/${GEM_NAME}-${VERSION}.gem"

echo "Gem published successfully!"
echo "Download URL: https://artifactory.pnnl.gov/artifactory/gems-pnnl/gems/${GEM_NAME}-${VERSION}.gem"
```

### Rake Task for Publishing

```ruby
# In your Rakefile
desc "Publish gem to PNNL Artifactory"
task :publish_artifactory do
  require_relative 'lib/building_sync_rails/version'
  
  gem_name = 'building_sync_rails'
  version = BuildingSyncRails::VERSION
  gem_file = "#{gem_name}-#{version}.gem"
  
  username = ENV['ARTIFACTORY_USERNAME'] || raise("Set ARTIFACTORY_USERNAME")
  api_token = ENV['ARTIFACTORY_API_TOKEN'] || raise("Set ARTIFACTORY_API_TOKEN")
  
  # Build gem
  sh "gem build #{gem_name}.gemspec"
  
  # Upload to Artifactory
  upload_url = "https://artifactory.pnnl.gov/artifactory/rubygems/gems/#{gem_file}"
  sh "curl -u#{username}:#{api_token} -T #{gem_file} \"#{upload_url}\""
  
  puts "Gem #{gem_file} published to PNNL Artifactory!"
end
```

## Best Practices

1. **Version Management:**
   - Always increment version numbers for new releases
   - Follow semantic versioning (MAJOR.MINOR.PATCH)
   - Tag releases in git

2. **Testing:**
   - Test gems in development environment before publishing
   - Verify gem installs correctly from Artifactory
   - Test with clean bundle install

3. **Documentation:**
   - Update README with installation instructions
   - Document breaking changes in CHANGELOG
   - Include Artifactory source in installation examples

4. **Coordination:**
   - Notify team members of new releases
   - Update dependent projects' Gemfiles
   - Coordinate with deployment schedules

## Support and Resources

- **PNNL IT Support:** For Artifactory access issues
- **Artifactory Documentation:** https://artifactory.pnnl.gov/
- **Ruby Gems Guide:** https://guides.rubygems.org/
- **Internal Wiki:** [Link to internal PNNL documentation if available]

## Example: building_sync_rails Gem

### Complete Publishing Workflow

```bash
# 1. Navigate to gem directory
cd /path/to/building_sync_rails

# 2. Update version in lib/building_sync_rails/version.rb
# Edit VERSION constant as needed

# 3. Build gem
gem build building_sync_rails.gemspec

# 4. Upload to Artifactory
curl -uUSERNAME:API_TOKEN \
  -T building_sync_rails-0.1.2.gem \
  "https://artifactory.pnnl.gov/artifactory/rubygems/gems/building_sync_rails-0.1.2.gem"

# 5. Commit and tag version
git add lib/building_sync_rails/version.rb
git commit -m "Bump version to 0.1.2"
git tag v0.1.2
git push origin master --tags
```

### Usage in Other Projects

```ruby
# In consuming project's Gemfile
source 'https://artifactory.pnnl.gov/artifactory/api/gems/gems-pnnl/' do
  gem 'building_sync_rails', '~> 0.1.2'
end
```

This comprehensive guide should cover all aspects of publishing gems to PNNL Artifactory, from initial setup through troubleshooting common issues.