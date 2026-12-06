from email_validator import EmailNotValidError, validate_email


def validate_contact_form(form):
    full_name = form.get("full-name", "").strip()
    email = form.get("email", "").strip()
    phone = form.get("phone", "").strip()
    subject = form.get("subject", "").strip()
    message = form.get("message", "").strip()

    if not all([full_name, email, subject, message]):
        return None, "Please fill in all the required fields"
    try:
        email = validate_email(email, check_deliverability=False).normalized
    except EmailNotValidError:
        return None, "Please enter a valid email address"

    fields = {
        "full_name": full_name,
        "email": email,
        "phone": phone,
        "subject": subject,
        "message": message,
    }

    return fields, None