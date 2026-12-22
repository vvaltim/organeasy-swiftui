# Tagbook do OrganEasy (Firebase Analytics)

Padrão: `docs/analytics-padrao.md` (seção 9). Código: `OrganEasyiOS/Application/AppAnalytics.swift`. Nada é enviado no modo vitrine. Nunca enviar valor, nome de conta, descrição ou texto digitado.

## Telas (`screen_view`, `screen_name`)

- `ad_consent`
- `assistant_chat`
- `assistant`
- `entry_form`
- `home`
- `invest_asset_detail`
- `invest_filters`
- `invest_onboarding`
- `investments`
- `paywall_premium`
- `paywall_remove_ads`
- `recurrences`
- `statement_import`
- `suggestion`

## Cliques (`ui_click`: `button_id`, `screen_name`)

| button_id | screen_name |
|---|---|
| `analyze_month` | `assistant` |
| `apply_recurrences_empty` | `home` |
| `apply_recurrences` | `home` |
| `apply` | `invest_filters` |
| `asset_row` | `investments` |
| `asset_save` | `investments` |
| `cancel` | `statement_import` |
| `cancel` | `suggestion` |
| `chat_send` | `assistant_chat` |
| `chat_shortcut` | `assistant_chat` |
| `clear_filters` | `investments` |
| `clear` | `invest_filters` |
| `close` | `entry_form` |
| `close` | `invest_asset_detail` |
| `close` | `paywall_premium` |
| `close` | `paywall_remove_ads` |
| `continue` | `ad_consent` |
| `continue` | `invest_onboarding` |
| `delete_confirm` | `entry_form` |
| `delete` | `entry_form` |
| `entry_row` | `home` |
| `entry_toggle_paid` | `home` |
| `filter_chip` | `investments` |
| `filters` | `investments` |
| `finish` | `invest_onboarding` |
| `import_statement` | `assistant` |
| `import` | `statement_import` |
| `invert_toggle` | `statement_import` |
| `locked_row` | `investments` |
| `month_next` | `home` |
| `month_previous` | `home` |
| `new_entry` | `home` |
| `open_chat` | `assistant` |
| `payment_date_toggle` | `entry_form` |
| `plan` | `paywall_premium` |
| `promo_banner` | `assistant` |
| `prompt_later` | `home` |
| `prompt_rate` | `home` |
| `prompt_suggest` | `home` |
| `rate_app` | `assistant` |
| `recurrence_toggle` | `recurrences` |
| `recurrences` | `home` |
| `recurring_toggle` | `entry_form` |
| `redo_profile_confirm` | `investments` |
| `redo_profile` | `investments` |
| `reminder_toggle` | `assistant` |
| `remove_ads` | `assistant` |
| `restore` | `paywall_premium` |
| `restore` | `paywall_remove_ads` |
| `retry` | `investments` |
| `risk_<option.rawValue>` | `invest_onboarding` |
| `save` | `entry_form` |
| `sector_<option.rawValue>` | `invest_onboarding` |
| `sector_<option.rawValue>` | `investments` |
| `see_savings` | `assistant` |
| `send_suggestion` | `assistant` |
| `sort` | `investments` |
| `start` | `invest_onboarding` |
| `subscribe` | `paywall_premium` |
| `subscribe` | `paywall_remove_ads` |
| `tab_<tab.rawValue>` | `tab.rawValue` |
| `unlock_banner` | `investments` |
| `unlock_fundamentals` | `invest_asset_detail` |
| `upcoming_mark_paid` | `assistant` |

## Eventos

- `ad_fail`
- `ad_impression`
- `ad_offer_declined`
- `ad_reward`
- `ad_show`
- `ad_unavailable`
- `consent_att_result`
- `consent_popup_view`
- `paywall_close`
- `paywall_view`
- `products_load_fail`
- `purchase_cancel`
- `purchase_fail`
- `purchase_pending`
- `purchase_start`
- `purchase_success`
- `rate_app_tapped`
- `reminders_toggle`
- `restore_fail`
- `restore_start`
- `restore_success`
- `review_requested`
- `suggestion_prompt_shown`
- `suggestion_sent`
- `widget_open`

Investimentos: eventos do enum `InvestmentEvent`.

## Propriedades do usuário

- `is_premium`: true/false
- `app_lang`: idioma do app

## Erros (Sentry, projeto `organeasy`)

Tag `step`: `purchase`, `restore`, `products`, `login`, `ads`, `legacy_import`, `statement_import`. Código: `OrganEasyiOS/Application/ErrorTracking.swift`.
