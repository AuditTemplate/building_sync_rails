# Updating BuildingSync Schema Documentation

**Author:** Borkum, Mark I  
**Last Modified:** June 9, 2021  
**Updated:** October 24, 2025

This document describes how to update the Audit Template codebase(s) to reflect upstream changes to the BuildingSync XML schema document.

## Prerequisites

Before starting the update process, ensure you have the following repositories cloned:

1. **building_sync_rails repository:**
   ```bash
   git clone git@devops.pnnl.gov:bto-data-tools/building_sync_rails.git
   cd building_sync_rails
   git checkout master
   ```

## Instructions

The following instructions assume that all prerequisites are installed and configured.

### Step 1: Update building_sync_rails gem

1. **Navigate to the building_sync_rails repository directory:**
   ```bash
   cd /path/to/building_sync_rails
   ```

2. **Execute the XSD to Ruby conversion:**
   ```bash
   bundle exec rake app:building_sync_rails:xsd2ruby
   ```

3. **Update the gem version:**
   - Edit `lib/building_sync_rails/version.rb` file
   - The `VERSION` constant on line 2 follows Semantic Versioning
   - Increment the PATCH component of the VERSION constant
   - Example: change `"0.1.2"` to `"0.1.3"`

4. **Commit the changes:**
   ```bash
   git add lib/ public/
   git commit -m "Reflect upstream changes to BuildingSync XML schema document."
   git push
   ```

### Step 2: Build and Deploy building_sync_rails gem to PNNL Artifactory

#### Method A: Using Web Interface

1. **Build the gem:**
   ```bash
   cd /path/to/building_sync_rails
   bundle exec rake build
   ```
   This creates a new `pkg/building_sync_rails-VERSION.gem` file.

2. **Deploy via Artifactory Web Interface:**
   - Navigate to https://artifactory.pnnl.gov/ in web browser
   - Log in to PNNL Artifactory website
   - Use sidebar to navigate to "Artifactory" > "Artifacts"
   - Use content pane to navigate to "gems-pnnl" > "gems"
   - Click "Deploy" link (top-right of content pane)
   - Complete the deployment form:
     - **Target Repository:** `gems-pnnl`
     - **Single:** `pkg/building_sync_rails-VERSION.gem`
     - **Target Path:** `gems/building_sync_rails-VERSION.gem`
   - Click "Deploy" button

#### Method B: Using Command Line (Recommended)

1. **Build the gem:**
   ```bash
   gem build building_sync_rails.gemspec
   ```

2. **Upload using curl:**
   ```bash
   curl -u USERNAME:API_TOKEN \
     -T building_sync_rails-VERSION.gem \
     "https://artifactory.pnnl.gov/artifactory/rubygems/gems/building_sync_rails-VERSION.gem"
   ```

   Replace `USERNAME`, `API_TOKEN`, and `VERSION` with appropriate values.

### Step 3: Update as_rails_app application

1. **Navigate to as_rails_app repository directory:**
   ```bash
   cd /path/to/as_rails_app
   ```

2. **Create a new branch:**
   ```bash
   git checkout -b update-buildingsync-schema-VERSION
   ```

3. **Update the gem dependency:**
   - Edit the `Gemfile` file
   - Update the version of the `building_sync_rails` gem dependency
   - Example: `gem 'building_sync_rails', '~> 0.1.3'`

4. **Update Schematron-related code:**
   - Update `lib/rp/building_sync/schematron.rb` as necessary
   - Search for previous pull requests with text "Reflect upstream changes to BuildingSync XML" for reference

5. **Update other application code as necessary**

6. **Issue a pull request for the new branch**

### Step 4: Update Schematron documents on GitHub

1. **Generate New York City Energy Efficiency Report:**
   ```bash
   cd /path/to/as_rails_app
   bundle exec rake app:rp:building_sync:schematron["New York City Energy Efficiency Report"] > New_York_City_Energy_Efficiency_Report.xml
   ```

2. **Generate San Francisco Report:**
   ```bash
   bundle exec rake app:rp:building_sync:schematron["San Francisco Report"] > San_Francisco_Report.xml
   ```

3. **Move files to Schematron docs repository:**
   ```bash
   mv New_York_City_Energy_Efficiency_Report.xml /path/to/assetscore-schematron-docs/docs/Audit_Template/
   mv San_Francisco_Report.xml /path/to/assetscore-schematron-docs/docs/Audit_Template/
   ```

4. **Commit and push changes:**
   ```bash
   cd /path/to/assetscore-schematron-docs
   git add docs/
   git commit -m "Update Schematron documents for BuildingSync schema VERSION"
   git push
   ```

### Step 5: Final Integration

1. **Update BuildingSync write version in as_rails_app:**
   - Reference: https://stash.pnnl.gov/projects/AS/repos/as-rails-app/pull-requests/470/overview
   - Merge the pull request after the new version of BuildingSync is released and tested

## Troubleshooting

### Common Issues

1. **Bundler version conflicts:**
   ```bash
   gem install bundler:1.17.3
   bundle _1.17.3_ exec rake building_sync_rails:xsd2ruby
   ```

2. **XSD schema validation errors:**
   - Ensure the `public/BuildingSync.xsd` file uses local schema references
   - Check that `public/GreenBuildingXML_Ver6.01.xsd` exists and is accessible

3. **Artifactory authentication issues:**
   - Verify your API token is current and has write permissions
   - Check network connectivity to artifactory.pnnl.gov

### Version Management

Follow [Semantic Versioning](https://semver.org/) principles:

- **PATCH version** (0.1.2 → 0.1.3): Bug fixes, backward compatible changes
- **MINOR version** (0.1.3 → 0.2.0): New features, backward compatible
- **MAJOR version** (0.2.0 → 1.0.0): Breaking changes, not backward compatible

## Recent Updates and Examples

### BuildingSync 2.7.0 Update (October 2025)

**Pull Request:** [#2 - Updated xsd file to reflect BuildingSync 2.7.0](https://github.com/pnnl/building_sync_rails/pull/2)

**Changes Made:**
- Updated XSD file to reflect BuildingSync 2.7.0 schema changes
- Bumped gem version from 0.1.1 to 0.1.2
- Fixed schema location references to use local files instead of remote URLs

**Files Changed:**
- `public/BuildingSync.xsd` - Updated schema file with 2.7.0 changes
- `lib/building_sync_rails/version.rb` - Version bump to 0.1.2

**Schema Reference:**
- Upstream changes: [BuildingSync Schema PR #518](https://github.com/BuildingSync/schema/pull/518/files#diff-64393aee98cd0f73402be30b4800f2ac497b4a5a06a591db6b3c207ca023e8eb)
- BuildingSync Schema Repository: https://github.com/BuildingSync/schema/

**Publishing:**
After the PR is merged, the gem should be published to both:
1. **PNNL Artifactory** (internal use): https://artifactory.pnnl.gov/artifactory/gems-pnnl/
2. **RubyGems.org** (public use): https://rubygems.org/gems/building_sync_rails

**Publishing Commands:**
```bash
# Build the gem
gem build building_sync_rails.gemspec

# Publish to RubyGems.org (requires RubyGems account and API key)
gem push building_sync_rails-0.1.2.gem

# Publish to PNNL Artifactory
curl -u USERNAME:API_TOKEN \
  -T building_sync_rails-0.1.2.gem \
  "https://artifactory.pnnl.gov/artifactory/rubygems/gems/building_sync_rails-0.1.2.gem"
```

## Related Links

- [BuildingSync Schema Repository](https://github.com/BuildingSync/schema)
- [PNNL Artifactory](https://artifactory.pnnl.gov/)
- [Semantic Versioning](https://semver.org/)
- [Ruby Gems Documentation](https://guides.rubygems.org/)

## Notes

- Always test the updated gem in a development environment before deploying to production
- Coordinate with the development team before making breaking changes
- Document any schema-specific changes or migration requirements
- Keep backup copies of working configurations