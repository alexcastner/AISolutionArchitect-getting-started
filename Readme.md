## Smart Home Lighting Assistant

An AI-powered chat agent that controls smart home lights, built with [Microsoft Semantic Kernel](https://github.com/microsoft/semantic-kernel) and Azure OpenAI.

### What It Does

This is an interactive console chat agent that can:

- **List lights** — ask about your available lights and their current state
- **Control lights** — turn individual lights on or off by name
- **Conversational** — responds naturally and confirms every action it takes

The agent uses Semantic Kernel's automatic function calling to invoke a `LightsPlugin` with mock light data (Table Lamp, Porch light, Chandelier).

### Zero-to-Chat in Minutes

This project is designed to get you from nothing to a working AI chat agent as fast as possible. A single `az deployment group create` command provisions everything you need in Azure — the OpenAI account, model deployment, and RBAC permissions — with no portal clicks, no API keys to copy, and no manual configuration. Combined with `DefaultAzureCredential`, your local identity flows straight through to Azure, so you can `dotnet run` and start chatting immediately after deployment.

### Project Structure

| File | Purpose |
|---|---|
| `Program.cs` | App entry point — configures Semantic Kernel, chat loop, and system prompt |
| `LightsPlugin.cs` | Semantic Kernel plugin with `get_lights` and `change_state` functions |
| `infra/main.bicep` | Bicep template to provision Azure OpenAI with Entra ID authentication |

### Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/download)
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- An Azure subscription

### Deploy Azure Resources

The `infra/main.bicep` file provisions:
- An Azure OpenAI account (with API key auth disabled — Entra ID only)
- A `gpt-4o` model deployment
- **Cognitive Services OpenAI Contributor** role assignment for your user

1. Log in to Azure:

    ```sh
    az login
    az account set --subscription "<your-subscription-id>"
    ```

2. Create a resource group (or use an existing one):

    ```sh
    az group create --name rg-getting-started --location eastus2
    ```

3. Deploy the Bicep template:

    **Bash**
    ```sh
    az deployment group create \
      --resource-group rg-getting-started \
      --template-file infra/main.bicep \
      --parameters userPrincipalId=$(az ad signed-in-user show --query id -o tsv) \
                   userName=$(az ad signed-in-user show --query mailNickname -o tsv)
    ```

    **PowerShell**
    ```powershell
    $principalId = az ad signed-in-user show --query id -o tsv
    $userName = az ad signed-in-user show --query mailNickname -o tsv

    az deployment group create `
      --resource-group rg-getting-started `
      --template-file infra/main.bicep `
      --parameters userPrincipalId=$principalId userName=$userName
    ```

    > **Note:** If Visual Studio uses a different identity than your Azure CLI, pass it via `additionalPrincipalIds`:
    > ```powershell
    > --parameters additionalPrincipalIds='["<other-principal-id>"]'
    > ```

4. Note the outputs — you'll need `openAiEndpoint` and `modelDeploymentName` for the next step.

### Configure User Secrets

This project uses [user secrets](https://learn.microsoft.com/aspnet/core/security/app-secrets) to store configuration values. Run the following commands using the outputs from the deployment:

```sh
dotnet user-secrets init
dotnet user-secrets set "AzureOpenAI:ModelId" "<modelDeploymentName from output>"
dotnet user-secrets set "AzureOpenAI:Endpoint" "<openAiEndpoint from output>"
```

| Secret | Description |
|---|---|
| `AzureOpenAI:ModelId` | The deployed model name (e.g., `gpt-4o`) |
| `AzureOpenAI:Endpoint` | Your Azure OpenAI resource endpoint URL |

### Run the Application

```sh
dotnet run
```

Authentication is handled automatically via [`DefaultAzureCredential`](https://learn.microsoft.com/dotnet/azure/sdk/authentication/), which uses your Azure CLI login session or Visual Studio's Azure Service Authentication. No API key is required.

### Example Session

```
Welcome! I'm your smart home lighting assistant.
I can help you check the status of your lights and turn them on or off.
Try asking things like:
  - "What lights do I have?"
  - "Turn on the porch light"
  - "Turn off all the lights"

User > What lights do I have?
Assistant > You have 3 lights: Table Lamp (off), Porch light (off), and Chandelier (on).

User > Turn on the porch light
Assistant > Done! The Porch light is now on.