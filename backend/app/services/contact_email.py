from email.message import EmailMessage
import os
import smtplib
import ssl



def build_contact_email(fields, sender, recipient):
    email = EmailMessage()
    email["From"] = sender
    email["To"] = recipient
    email["Reply-To"] = fields["email"]
    email["Subject"] = "New Marvtech contact message"

    email.set_content(
        f"Name: {fields['full_name']}\n"
        f"Email: {fields['email']}\n"
        f"Phone: {fields['phone'] or 'Not provided'}\n"
        f"Subject: {fields['subject']}\n\n"
        f"{fields['message']}"
    )
    return email

def send_contact_email(email, api_key):

    with smtplib.SMTP_SSL(
        "smtp.resend.com",
        465,
        timeout=10,
        context=ssl.create_default_context(),
    ) as smtp:
        smtp.login("resend", api_key)
        smtp.send_message(email)