# Azure Arc Managed Identity Token Scripts

This repository contains bash scripts for obtaining and analyzing Azure Arc Managed Identity access tokens.

## Prerequisites

- **Azure Arc-enabled server**: These scripts must be run on a machine that is registered with Azure Arc
- **Required tools**:
  - `curl` - for making HTTP requests
  - `jq` - for JSON parsing and formatting
  - `base64` - for decoding JWT token claims

## Scripts Overview

### 1. `get_access_token.sh`

A flexible script that retrieves an access token for any specified Azure resource using Azure Arc Managed Identity.

#### Usage

```bash
./get_access_token.sh <resource>
```

#### Parameters

- `<resource>`: The Azure resource URI for which you want to obtain an access token

#### Examples

```bash
# Get token for Microsoft Graph API
./get_access_token.sh https://graph.microsoft.com

# Get token for Azure Resource Manager
./get_access_token.sh https://management.azure.com

# Get token for Key Vault
./get_access_token.sh https://vault.azure.net
```

#### Output

Returns a JSON response containing the access token and related metadata:

```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiIs...",
  "expires_in": "3599",
  "expires_on": "1234567890",
  "not_before": "1234567890",
  "resource": "https://graph.microsoft.com",
  "token_type": "Bearer"
}
```

### 2. `test_token.sh`

A more advanced script that not only retrieves an access token for Microsoft Graph but also decodes and displays the JWT token claims for inspection.

#### Usage

```bash
./test_token.sh
```

#### What it does

1. Requests an access token for Microsoft Graph (`https://graph.microsoft.com`)
2. Extracts the access token from the JSON response
3. Decodes the JWT token's payload (claims section)
4. Displays the decoded claims in a formatted JSON structure

#### Output

Displays the decoded JWT claims, which typically include:

- `aud` (audience): The intended recipient of the token
- `iss` (issuer): Who issued the token
- `iat` (issued at): When the token was issued
- `exp` (expires): When the token expires
- `sub` (subject): The subject of the token
- `oid` (object ID): The object ID of the managed identity
- Additional Azure-specific claims

## How It Works

Both scripts utilize the Azure Arc Managed Identity endpoint to obtain access tokens:

1. **Initial Request**: The scripts make a request to the local Azure Arc metadata endpoint (`http://localhost:40342/metadata/identity/oauth2/token`)
2. **Authentication Challenge**: The endpoint responds with a `WWW-Authenticate` header containing a path to a local authentication file
3. **Token Retrieval**: The scripts read the authentication file and use its contents to make an authenticated request for the access token

## Security Notes

- These scripts only work on Azure Arc-enabled machines
- The local metadata endpoint (`localhost:40342`) is only accessible from within the Arc-enabled machine
- Access tokens are temporary and expire (typically after 1 hour)
- The authentication file contains sensitive information and should be handled securely

## Troubleshooting

### Common Issues

1. **"Connection refused" error**: Ensure the machine is properly registered with Azure Arc
2. **"jq: command not found"**: Install jq using your package manager (e.g., `sudo apt install jq` on Ubuntu)
3. **Empty response**: Check that the managed identity has the necessary permissions for the requested resource
4. **Invalid token**: Verify that the resource URI is correct and properly formatted

### Debugging

Uncomment the debug lines in `test_token.sh` (lines starting with `#echo "debug:`) to see intermediate values during token processing.

## Use Cases

- **Automation scripts**: Authenticate to Azure services from Arc-enabled servers
- **Monitoring**: Retrieve tokens for Azure monitoring APIs
- **Data access**: Access Azure Key Vault, Storage, or other Azure services
- **Token inspection**: Analyze token claims for debugging or auditing purposes

## License

These scripts are provided as-is for educational and operational purposes.
