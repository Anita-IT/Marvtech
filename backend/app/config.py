
import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    SECRET_KEY = os.getenv("SECRET_KEY")
    BLOG_COMMENTS_DB = os.getenv("BLOG_COMMENTS_DB")

    RESEND_API_KEY = os.getenv("RESEND_API_KEY")

    CONTACT_EMAIL_FROM = os.getenv("CONTACT_EMAIL_FROM")

    CONTACT_EMAIL_TO = os.getenv("CONTACT_EMAIL_TO")
