/**
 * The one name-to-email rule.
 *
 * The app and this Worker must agree exactly: the app signs in with the email
 * it derives, and the Worker creates the account under the email it derives.
 * This file is the source of truth for the shape; `shared/name_to_email_cases.json`
 * is the table both sides are tested against.
 */
export const DOMAIN = 'teampulse.app';

export function emailForName(name) {
  const handle = String(name ?? '')
    .trim()
    .toLowerCase()
    // Any run of whitespace becomes one dot: "Ahmed  Ali" -> ahmed.ali.
    .replace(/\s+/g, '.')
    // Everything that cannot appear in the local part is dropped, Arabic
    // letters included, so a name with no Latin letters yields nothing.
    .replace(/[^a-z0-9.]/g, '')
    // Never two dots in a row, and never a dot at either end.
    .replace(/\.{2,}/g, '.')
    .replace(/^\.+|\.+$/g, '');
  if (handle === '') return null;
  return `${handle}@${DOMAIN}`;
}
