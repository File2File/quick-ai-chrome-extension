# Privacy Policy for Quick AI Chrome Extension

**Last updated:** December 2024

## Overview
Quick AI is a browser extension that provides AI-powered text assistance (translation, grammar correction, text improvement). We are committed to protecting your privacy.

## Data Collection
**We do not collect, store, or transmit any personal data to our servers.**

All information is stored locally in your browser using Chrome's storage API:
- API keys (Gemini/OpenAI) — stored in your browser's local storage only
- User preferences (language, model selection, widget settings) — stored locally
- Selected text — sent directly to AI provider, never stored

## How It Works
1. You select text or type in an input field
2. Text is sent directly from your browser to the AI provider you chose (Google or OpenAI)
3. AI response is displayed in your browser
4. Nothing is saved or logged

## Third-Party Services
The extension connects to AI APIs based on your choice:

| Provider | API Endpoint | Privacy Policy |
|----------|--------------|----------------|
| Google Gemini | generativelanguage.googleapis.com | [Google AI Terms](https://ai.google.dev/terms) |
| OpenAI | api.openai.com | [OpenAI Privacy](https://openai.com/privacy) |

Your text is sent directly to these services for processing. We recommend reviewing their privacy policies.

## Data Storage
- ✅ All data stored locally in your browser
- ❌ No server-side storage
- ❌ No analytics or tracking
- ❌ No cookies
- ❌ No data collection
- ❌ No advertising

## Permissions Explained
| Permission | Why Needed |
|------------|------------|
| contextMenus | To show "Quick AI" option when you right-click selected text |
| storage | To save your API keys and preferences locally |
| activeTab | To read selected text on the current page |
| scripting | To display the AI widget and response popups |

## Your Rights
- You can delete all stored data by removing the extension
- You can view stored data in Chrome DevTools → Application → Storage
- You control which AI provider receives your data

## Changes to This Policy
We may update this privacy policy occasionally. Changes will be reflected in the "Last updated" date.

## Open Source
This extension is open source. You can review the code at:
https://github.com/File2File/quick-ai-chrome-extension

## Contact
For questions about this privacy policy, create an issue on GitHub or contact the developer.

---

**Summary:** Your data stays in your browser. We don't collect anything.
