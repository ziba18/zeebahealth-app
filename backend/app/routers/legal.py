"""Public privacy policy and terms pages.

Served as plain HTML so there is one public URL for each (the App Store listing needs a
privacy policy URL, and the app links here). Keep them true to what the app actually does:
update this file whenever the app starts collecting or sharing something new.

Reviewed against UK GDPR, the DPA 2018, the Data (Use and Access) Act 2025, PECR, the Consumer
Contracts Regulations 2013 and Apple's subscription rules on 1 December 2026: see policy.md at the
repo root for the findings, the data life-cycle map and what is still open.

OWNER: the [OWNER: ...] values below must be filled in before this is deployed. The test
tests/test_legal_pages.py fails while any "[" placeholder is left, on purpose.
"""
from fastapi import APIRouter
from fastapi.responses import HTMLResponse

from app.config import settings

router = APIRouter(tags=["legal"])

EFFECTIVE_DATE = "1 December 2026"

# Only the owner can supply these. LEGAL_CONTROLLER (server setting) must also be the real legal name of
# the person or company responsible, not the app name.
CONTROLLER_ADDRESS = "[OWNER: postal address of the controller]"
ICO_REGISTRATION = "[OWNER: ICO registration number]"

# Colours from the app's "Warm Paper, Deep Ink" palette (constants/zeebaUI.ts).
_PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title} · Zeeba Health</title>
<style>
  body {{ margin: 0; background: #F7F3EE; color: #1F1B18;
         font: 17px/1.55 -apple-system, BlinkMacSystemFont, "Inter", "Segoe UI", sans-serif; }}
  main {{ max-width: 680px; margin: 0 auto; padding: 32px 16px 64px; }}
  .brand {{ color: #5A534D; font-weight: 600; }}
  h1 {{ font-family: Georgia, "Times New Roman", serif; font-weight: 400; font-size: 34px;
        line-height: 1.2; margin: 24px 0 4px; }}
  h2 {{ font-size: 19px; margin: 32px 0 8px; }}
  .meta {{ color: #5A534D; font-size: 15px; margin: 0 0 24px; }}
  li {{ margin: 6px 0; }}
  a {{ color: #1F1B18; }}
  hr {{ border: 0; border-top: 1px solid #E2DAD0; margin: 40px 0 16px; }}
</style>
</head>
<body><main>
<div class="brand">Zeeba Health</div>
<h1>{title}</h1>
<p class="meta">Effective {date}</p>
{body}
<hr>
<p class="meta">Questions? Email <a href="mailto:{email}">{email}</a>.</p>
</main></body>
</html>"""

_PRIVACY = """
<p>Zeeba Health helps you record your pain and symptoms and bring a clear, dated summary to your
doctor. What you record is health information, which UK law treats as especially sensitive, so this
page explains plainly what we store, why, where, who else handles it, how long we keep it and how to
delete it.</p>
<p><strong>In short:</strong> your records are stored in the UK and are private to your account. We
store them only with your explicit consent. We never sell them, use them for adverts, send them to an
AI service or share them unless you do. You can delete everything in the app at any time.</p>

<h2>Who is responsible</h2>
<p>{controller} is the data controller: the one responsible for your information under UK data
protection law (the UK GDPR and the Data Protection Act 2018). Contact: <a href="mailto:{email}">{email}</a>,
or write to {controller}, {address}. Registered with the UK data protection regulator, the
Information Commission (still known as the ICO), number {ico}.</p>

<h2>What we store on our server</h2>
<ul>
  <li><strong>Your account:</strong> your email address and name, whether your email address is
  confirmed, and when you joined. If you sign up with an email and password, we store your password
  only in hashed form, never as plain text. If you use Sign in with Apple or Google, we receive your
  email address (and your name, if you share it) from them; we never see your Apple or Google
  password.</li>
  <li><strong>Your health information:</strong> symptoms and pain in your own words and how strong
  they were, the parts of your body you mark on the body picture (for example lower tummy or left hip),
  bleeding and period days, your usual cycle and period length if you give them, treatments you have
  tried (medicines and others, such as physio or diet changes) and whether they helped, appointments
  (who you saw, what you said, what you were told and what happened next), the days your symptoms
  stopped you working, studying, keeping plans or sleeping, health history and notes for your doctor.
  If you type the name of a doctor, nurse or clinic, we store it as part of your note; you don't need
  to name anyone.</li>
  <li><strong>Your settings:</strong> time zone, reminder time and on/off choices, whether you have
  finished setting up, and your date of birth if you choose to give it.</li>
  <li><strong>Your consent:</strong> the date and time you agreed to us storing your health
  information, and which version of the wording you saw.</li>
  <li><strong>One-time codes:</strong> when we email you a code, we keep only a scrambled (hashed)
  copy of it. It works for 15 minutes and is removed when it is used or replaced, or when you delete
  your account.</li>
  <li><strong>Security information:</strong> to stop password guessing, our server counts sign-in
  attempts for each email address and internet (IP) address, in memory only, for 15 minutes. Our
  hosting provider also keeps standard request logs (IP address, time, the address requested, and
  app or browser details), which never contain what you record.</li>
</ul>

<h2>What stays on your phone</h2>
<ul>
  <li>Your sign-in, kept in the phone's secure storage (Keychain or Keystore).</li>
  <li>A copy of your account details and records, so you can open the app and read them without a
  connection, and notes you wrote offline until they are sent. This copy is encrypted with a key kept
  in the phone's secure storage.</li>
  <li>Small choices that only matter on that phone: whether the period tracker tool is on (and your
  answer to "Do you have periods?"), app lock, and which tips you have seen.</li>
  <li>What you tell Zeeba in the first conversation, and what you track each day (for example tiredness,
  sleep, mood, coffee or anything you name yourself), and the medicines you tick as taken. They are never sent to us. Your daily answers are
  added to the report and the files you make on your phone, and leave it only when you share one. Mood is
  left out of the report unless you switch it on. They are not backed up, so they do not come back on a
  new phone.</li>
  <li>Reminders are scheduled on your phone; we don't send them from our servers, and they never
  contain advertising.</li>
  <li>Medicine and appointment reminders you set yourself (the time, the day, and a name if you
  type one). They stay on your phone and are never sent to us or added to your report. If you add
  the Zeeba Health widget to your home screen, it shows the times of your next reminders there.
  Alerts and the widget say only "Medicine" or "Appointment" unless you switch "Show names" on;
  anyone who can see your screen can read what they show.</li>
  <li>The last summary PDF you shared, until you make a new one or sign out.</li>
</ul>
<p>Signing out or deleting your account removes these from the phone. We only store on your phone
what the app needs to do what you ask, so we don't need separate permission for it, and we don't use
cookies or advertising identifiers.</p>
<p>If you use voice input, your speech is turned into text on your phone by the phone's own speech
recognition, set to work on the device. The app only offers voice where the phone can do this
without sending audio away. We don't receive audio recordings.</p>

<h2>Why we are allowed to</h2>
<ul>
  <li><strong>Your health information</strong> is stored only with your
  <strong>explicit consent</strong>, which the app asks for before you record anything (UK GDPR Article 6(1)(a) and
  Article 9(2)(a)). You can withdraw it at any time, as easily as you gave it: delete your account in
  the app, or email us and we will delete your health information. Withdrawing doesn't make what we did
  before unlawful.</li>
  <li><strong>Your account details, settings and codes</strong> are used because we need them to
  provide the app you signed up for (Article 6(1)(b)).</li>
  <li><strong>Your consent record</strong> is kept because the law requires us to be able to show you
  agreed (Article 6(1)(c) and Article 7(1)).</li>
  <li><strong>Keeping the service secure</strong>, such as limiting repeated sign-in attempts and
  keeping request logs, is in our legitimate interests and yours (Article 6(1)(f)). You can object to
  this; we will stop unless we have a strong reason to continue, such as stopping an attack.</li>
</ul>

<h2>How we use it</h2>
<ul>
  <li>To run the app for you: keeping you signed in, saving what you record, showing it back as charts,
  and building your summary for your doctor.</li>
  <li>To email you a code when you confirm your address or reset your password. These are the
  only emails the app sends; we don't send marketing.</li>
</ul>
<p>We don't sell your information, show you ads, or use it for advertising. We don't track you
across other apps or websites, and the app contains no analytics or advertising tools. We don't send
what you record to any AI service, and we don't use it to train AI. We don't use it for research.
Nothing in the app makes decisions about you automatically, and we don't build a profile of you.</p>

<h2>Who can see it</h2>
<ul>
  <li><strong>You.</strong> Your records are private to your account.</li>
  <li><strong>Your doctor or anyone else</strong>, only if you choose to show or share your summary
  yourself. Once you share a PDF, the person who receives it controls their copy.</li>
  <li><strong>Our service providers</strong> (processors), which store and run things for us under a
  contract and may not use your information for anything else:
    <ul>
      <li>Supabase: hosts our database, in the United Kingdom (London).</li>
      <li>Google Cloud: runs our server (Cloud Run) in the United Kingdom (London). Requests reach it
      through Firebase Hosting, Google's worldwide network, which passes them on without storing what
      you record.</li>
      <li>Render (United States): runs an older copy of our server that is connected to the same
      database, kept running for a related app. The Zeeba Health app does not send your information
      to it.</li>
      <li>Resend (United States): sends the code emails. It receives your email address and the code,
      nothing else.</li>
    </ul>
  </li>
  <li><strong>Apple and Google</strong>, only if you sign in with them. They run their own sign-in
  services under their own privacy policies.</li>
</ul>
<p>We will disclose information if the law requires us to, and only what is required.</p>

<h2>Paid plan</h2>
<p>Zeeba Health does not sell anything yet. If we add a paid plan, Apple will take the payment
through your Apple ID, and RevenueCat (United States), our subscription service, will receive a random
account number, what you bought, when, and its renewal status, so we can confirm it. We would never
receive your card details. We will update this page before that starts.</p>

<h2>Information sent outside the UK</h2>
<p>Your health records are stored in the UK. Render and Resend are in the United States, and our
other providers' support staff may sometimes reach data from outside the UK. Where that happens, the
transfer is protected in one of the ways UK law allows: the UK&ndash;US data bridge, for providers
certified to it, or the UK International Data Transfer Agreement or Addendum, which binds the provider
to UK standards. Email us for a copy of the safeguard that applies.</p>

<h2>How it is protected</h2>
<p>Information travels between the app and our server over encrypted connections (HTTPS) and is
encrypted on our providers' disks. Passwords and codes are hashed. Only the account that created a
record can read it through the app; our database cannot be reached from the internet without the
server's password. Your records are not end-to-end encrypted: our providers hold them for us, and
we only look at them to keep the service running or when you ask us to. You can also lock the app
with Face ID, Touch ID or your passcode (Profile &rarr; App lock). If a breach puts you at high risk,
we will tell you without undue delay, and we report breaches to the Information Commission within
72 hours where the law requires it.</p>

<h2>How long we keep it, and deleting it</h2>
<ul>
  <li>Your account, health information, settings and consent record: for as long as you have an
  account.</li>
  <li>One-time codes: they stop working after 15 minutes and are removed when used or replaced.
  Sign-in attempt counts: 15 minutes. Request logs: kept by Google Cloud for about 30 days.</li>
  <li>The copy on your phone: until you sign out or delete your account.</li>
</ul>
<p>You can delete your account at any time in the app: <strong>Profile &rarr; Delete account</strong>.
That permanently deletes your account and everything you've saved from our database, straight away.
If our database provider keeps backups, a copy can remain in them for up to 7 days before it is
overwritten; we never restore a deleted account from them.</p>

<h2>Your rights</h2>
<p>Under UK data protection law you can ask us for a copy of your information, ask us to correct
it, delete it, or limit how we use it, receive it in a form you can take elsewhere, object to how we
use it, and withdraw your consent at any time. It is free. Email us; we may ask you to confirm it is
you (usually by writing from the address on your account), and we will answer within one month, or
tell you within that month if a complex request needs up to two months more.</p>

<h2>Complaints</h2>
<p>If you are unhappy with how we have handled your information, please tell us first at
<a href="mailto:{email}">{email}</a>. We will acknowledge your complaint within 30 days, look into it
without undue delay and tell you the outcome. You also have the right to complain to the
Information Commission (ICO) at <a href="https://ico.org.uk/make-a-complaint/">ico.org.uk</a> or on
0303 123 1113.</p>

<h2>Age</h2>
<p>Zeeba Health is for people aged 16 and over, and we don't knowingly collect information from
anyone younger. The app asks you to confirm you are 16 or over before you record anything. If you
think someone under 16 is using it, email us and we will delete their account.</p>

<h2>Changes</h2>
<p>If we change what we collect or how we use it, we'll update this page and its date, and tell you
in the app before the change affects you. If a change affects how we use your health information,
we will ask for your consent again.</p>
"""

_TERMS = """
<p>These terms are an agreement between you and {controller} ("we"), {address}. They apply when you
use the Zeeba Health app. By creating an account, you agree to them. Our
<a href="/privacy">privacy policy</a> explains how we handle your information.</p>

<h2>Who can use it</h2>
<p>You must be 16 or over to use Zeeba Health.</p>

<h2>What Zeeba Health is, and isn't</h2>
<p>Zeeba Health helps you record your pain and symptoms and prepare a summary to take to a doctor.
It shows back what you recorded. <strong>It is not a medical service</strong>: it doesn't diagnose
conditions, give medical advice, or recommend treatment, and it doesn't replace a doctor. If you are
worried about your health, talk to a doctor or call NHS 111. In an emergency, call 999.</p>

<h2>Your account</h2>
<ul>
  <li>Give a real email address you can use, and keep your password to yourself.</li>
  <li>You're responsible for what happens under your account.</li>
  <li>You can delete your account at any time in the app (Profile &rarr; Delete account).</li>
</ul>

<h2>Your information</h2>
<p>What you record belongs to you. You let us store and process it only to run the app for
you, as described in our <a href="/privacy">privacy policy</a>.</p>

<h2>Using Zeeba Health fairly</h2>
<p>Don't use Zeeba Health to harm others, to try to get into other people's accounts, or to disrupt
the service.</p>

<h2>Paid plan</h2>
<p>Zeeba Health is free to use today. If we offer a paid plan, the price, what it includes and how
often it renews will be shown in the app before you buy, and these points will apply:</p>
<ul>
  <li>You buy it from Apple through your Apple ID, under Apple's terms. Apple charges you and handles
  refunds.</li>
  <li>A subscription renews automatically at the end of each period unless you turn off auto-renew at
  least 24 hours before the period ends, in your iPhone's Settings &rarr; your name &rarr; Subscriptions.
  Deleting the app or your Zeeba Health account does not cancel it.</li>
  <li>If a free trial is offered, you will be charged when it ends unless you cancel before then.</li>
  <li>Your right to cancel within 14 days, and refunds, are handled by Apple (reportaproblem.apple.com).</li>
</ul>

<h2>The service</h2>
<p>We do our best to keep Zeeba Health running and your information safe, and to provide it with
reasonable care and skill. We can't promise it will always be available or free of errors, so please
keep your own note of anything important. We may change or stop parts of the app; if we ever shut it
down, we'll give you notice so you can save what you need. We may suspend accounts that break these
terms; unless there is an urgent reason, we will tell you first.</p>

<h2>Limits</h2>
<p>As far as the law allows, we aren't liable for losses that were not foreseeable, or for decisions
made based on what's recorded in the app. Nothing in these terms limits rights you have under
consumer law, and nothing excludes liability for death or personal injury caused by our
negligence, or for fraud.</p>

<h2>Apple</h2>
<p>If you got the app from the App Store, these terms are between you and us, not Apple. Apple is not
responsible for the app or its support, and Apple and its subsidiaries may enforce these terms as a
third party. Apple's Standard Licensed Application End User License Agreement also applies to the
app.</p>

<h2>Changes</h2>
<p>If we change these terms, we'll update this page and its date, and tell you in the app
before a significant change takes effect.</p>

<h2>The law</h2>
<p>These terms are governed by the law of England and Wales. If you live in Scotland or Northern
Ireland, you can also bring a claim in your local courts.</p>
"""


def _render(title: str, body: str) -> HTMLResponse:
    body = (body.replace("{controller}", settings.legal_controller).replace("{email}", settings.support_email)
            .replace("{address}", CONTROLLER_ADDRESS).replace("{ico}", ICO_REGISTRATION))
    return HTMLResponse(_PAGE.format(title=title, body=body, date=EFFECTIVE_DATE, email=settings.support_email))


@router.get("/privacy", response_class=HTMLResponse, include_in_schema=False)
def privacy_policy():
    return _render("Privacy policy", _PRIVACY)


@router.get("/terms", response_class=HTMLResponse, include_in_schema=False)
def terms_of_service():
    return _render("Terms of use", _TERMS)
