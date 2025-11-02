# Email Translations Update

This update ensures that Devise email notifications (password reset, email confirmation, etc.) are sent in the user's preferred language, matching the website's language selection.

## Changes Made

### 1. Database Migration
- Added `locale` column to `users` table with default value 'en'
- Migration file: `db/migrate/20251102024556_add_locale_to_users.rb`

### 2. User Model (`app/models/user.rb`)
- Added `before_validation :set_default_locale, on: :create` to ensure new users get a default locale
- Added `set_default_locale` private method to set locale to `I18n.default_locale` if not already set

### 3. ApplicationController (`app/controllers/application_controller.rb`)
- Updated `set_locale` method to:
  - First check if user is signed in and has a locale preference
  - Fall back to `params[:locale]`, Accept-Language header, or default locale
  - Automatically save user's locale preference when explicitly set via `params[:locale]`

### 4. Custom UserMailer (`app/mailers/user_mailer.rb`)
- Created custom Devise mailer that wraps all email methods with `I18n.with_locale`
- Sets locale based on user's stored preference before sending each email
- Maintains all default Devise mailer behavior

### 5. Devise Configuration (`config/initializers/devise.rb`)
- Configured Devise to use custom `UserMailer` instead of default `Devise::Mailer`

### 6. I18n Translations
- **English (`config/locales/en.yml`)**: Added complete email content translations
- **Russian (`config/locales/devise.ru.yml`)**: Added complete email content translations

Translations added for:
- `devise.mailer.confirmation_instructions` (greeting, instruction, action)
- `devise.mailer.reset_password_instructions` (greeting, instruction, action, ignore, note)
- `devise.mailer.unlock_instructions` (greeting, message, instruction, action)
- `devise.mailer.email_changed` (greeting, message_unconfirmed, message)
- `devise.mailer.password_change` (greeting, message)

### 7. Email Templates
Updated all Devise mailer templates to use I18n translations:
- `app/views/devise/mailer/confirmation_instructions.html.erb`
- `app/views/devise/mailer/reset_password_instructions.html.erb`
- `app/views/devise/mailer/unlock_instructions.html.erb`
- `app/views/devise/mailer/email_changed.html.erb`
- `app/views/devise/mailer/password_change.html.erb`

### 8. Other Changes
- Updated `.gitignore` to exclude `vendor/bundle` directory

## How It Works

1. **New Users**: When a user signs up, their locale is automatically set based on:
   - The `params[:locale]` if provided in the URL
   - The browser's Accept-Language header
   - Default to English ('en')

2. **Existing Users**: The migration will add the locale column with default 'en'. Users can change their language preference by:
   - Visiting the site with `?locale=ru` or `?locale=en` in the URL
   - Their preference is automatically saved

3. **Email Sending**: When Devise sends an email:
   - UserMailer checks the user's stored locale preference
   - Temporarily switches I18n locale to the user's preference
   - Renders the email template with appropriate translations
   - Switches back to the original locale

## Testing

To test this implementation:

1. Run the migration: `rails db:migrate`
2. Create a test user and set their locale to 'ru'
3. Trigger a password reset email
4. Verify the email is in Russian
5. Change user locale to 'en' by visiting `/?locale=en`
6. Trigger another password reset
7. Verify the email is now in English

## Example

If a user has their locale set to Russian ('ru'):
- Password reset email will show: "Здравствуйте test@example.com!"
- Button will say: "Изменить мой пароль"

If a user has their locale set to English ('en'):
- Password reset email will show: "Hello test@example.com!"
- Button will say: "Change my password"
