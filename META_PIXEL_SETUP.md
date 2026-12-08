# FYCO Meta Pixel and Conversions API setup

Pixel ID: `1595105345684397`

## What the storefront sends

- `PageView`: initial load and Flutter route changes
- `ViewContent`: product page opened
- `AddToCart`: add-to-cart action, with product, quantity, value and MAD
- `InitiateCheckout`: checkout screen opened, with cart value and MAD
- `Purchase`: successful order creation, with order value, item details and MAD

The browser Purchase event and server Purchase event use the same FYCO order code as `eventID` / `event_id` for Meta deduplication.

## Enable Conversions API

1. In Meta Events Manager, open this Pixel / Dataset and create a Conversions API access token.
2. In the Firebase project used by this repository, run:

   ```powershell
   firebase functions:secrets:set META_ACCESS_TOKEN
   ```

   Paste the token when prompted. Never commit the token to Git or put it in Flutter/browser code.
3. Deploy the functions:

   ```powershell
   firebase deploy --only functions
   ```

4. Check Firebase Functions logs for `Meta CAPI Purchase accepted` or a detailed rejection response.

Cloud Functions deployment requires a Firebase project with billing enabled (Blaze). The function deliberately does not send the delivery street address to Meta. Email and phone are SHA-256 hashed before sending; Meta browser identifiers are passed only when present.

## Verify in Meta Events Manager

1. Open Events Manager → your FYCO dataset → Test events.
2. Use the test-event workflow and complete a real test journey on the deployed website: product page, add to cart, checkout, then submit a test COD order.
3. Confirm each browser event appears with the expected value and `MAD` currency.
4. Confirm Purchase shows browser and server connection methods and is deduplicated using the shared order event ID.
5. Remove test orders from operational workflows as appropriate.

A code deployment alone cannot prove live delivery to Meta. The Events Manager test must be completed against the deployed site with the actual access token.

## Consent and privacy

Before enabling advertising tracking for visitors in jurisdictions requiring prior consent (including applicable EU/EEA visitors), connect the Pixel and Conversions API to a compliant consent-management flow. Do not send browser or server marketing events for visitors who have not granted the required advertising consent. Update the site's privacy and cookie notices to explain Meta measurement and matching.
