# 02 — UK law and regulation research (Zeeba Health)

**I am not a lawyer. This is not legal advice.** It is a reading of primary sources, opened on 13 November 2026, so the owner can decide and brief a solicitor. Every statement has the URL it came from. Anything I could not open is marked **NOT VERIFIED**.

Status: first full pass complete, 13 Nov 2026. How I read sources: web pages were fetched and summarised by a reading tool, so short quotes from web pages should be re-checked at the URL before anyone relies on the exact words. The four MHRA PDFs ([A], [A1], [A2], [C]) were read in full as text and are quoted directly. A list of everything not verified is in section 8.3.

## 1. The score question

### 1.0 Short answer (first cut, sources read in full)

**A "likelihood of PCOS" percentage or score makes the app a medical device.** MHRA's own guidance names this exact feature three times. An unregistered, unmarked device may not be placed on the GB market. The rest of the app (diary, charts, counts, PDF) sits on the safe side of the line as long as it only shows back what she recorded and the marketing makes no medical claim.

Sources for 1.0 to 1.3 unless another is given:
- **[A]** MHRA, "Medical device stand-alone software including apps (including IVDMDs)" v1.10g, 43 pages (revision table shows last touch "Oct-26 Contact email updated"). PDF: https://assets.publishing.service.gov.uk/media/6abf6c8c943e890cb55e5e52/Medical_device_stand-alone_software_including_apps__including_IVDMDs.pdf . Landing page: https://www.gov.uk/government/publications/medical-devices-software-applications-apps
- **[A1]** Appendix 1, Symptom checkers: https://assets.publishing.service.gov.uk/media/64a7d235c531eb000c650051/Appendix_1_-_symptom_checkers.pdf
- **[A2]** Appendix 2, Clinical calculators: https://assets.publishing.service.gov.uk/media/64a7d23c7a4c230013bba33e/Appendix_2_-_clinical_calculators.pdf
- **[B]** Medical Devices Regulations 2002 (SI 2002/618), regulation 2: https://www.legislation.gov.uk/uksi/2002/618/regulation/2 (page says up to date to 12 November 2026).

### 1.1 What the law and MHRA say (quotes)

- Legal definition, reg 2 [B]: a medical device is "any instrument, apparatus, appliance, software, material or other article" intended by the manufacturer for human use for diagnosis, prevention, monitoring, treatment or alleviation of disease (and other listed purposes). Software is named.
- "Intended purpose" is judged from labelling, instructions and promotional material [B]. MHRA [A p11] lists promotional material as: adverts, "App store description and category", the landing page, and the manufacturer's social media channels.
- The maker's own label does not decide it. [A p11]: "A manufacturer's stated view of their product is not solely determinative". An "objective observer such as the MHRA or an averagely informed consumer" can view it as a device.
- Disclaimers do not rescue it. [A p11]: "General disclaimers (for example 'this product is not a medical device') are not acceptable if medical claims are made or implied elsewhere". "For information only" does not work either.
- Testimonials count. [A p11]: "Anecdotal quotes and testimonials are considered to be implied claims by the manufacturer if they are repeated in product literature."
- Advice to the public [A p5]. Practical examples of device apps: "Those that tell you that you have a medical condition or disease or give you an individual percentage risk score of having one."
- Diagnosis page [A p20]. May be devices: "Apps and software that provide medical condition advice based on user entered data" and software that indicates "the risk that a specific patient has of developing a disease based on entered data for that patient". Unlikely to be devices: general recommendations "to seek further advice"; risk for "a broad group of the population". Trigger words: "Spots, Detects, Finds, Prognosis, Screening, Symptom Checker, Triage, Risk of, Measures, Predicts".
- Monitoring page [A p21]. Unlikely to be devices: "Apps and software that simply replace a written diary/log of symptoms that can be used when consulting with the patient's doctor. However, the addition of features that enhance the data presented may bring it into the remit of the UK MDR 2002." There "needs to be a link to a specific disease". A monitoring app "may qualify as a medical device if the output is intended to affect the treatment of an individual".
- Control of conception [A p25]. Unlikely to be devices: apps "that simply replace a written diary/log to track or display data related to a woman's menstrual cycle" and apps "that just provide tips or advice". Trigger words: Fertility, Ovulation, Menstruation, Contraception, IVF.
- Decision support [A p12]: usually a device "when it applies automated reasoning such as a simple calculation, an algorithm or a more complex series of calculations". Unlikely if it "just reproduces a paper document in digital format" or "offers only lifestyle treatment choices or referral advice (e.g. see your GP)". Most likely a device if it "results in a diagnosis or prognosis".
- Medical purpose flowchart [A p10]. Functions that are NOT a medical purpose when they are the only ones: "Patient medical education", "Monitors fitness/health/wellbeing", "Stores or transmits medical data without change".
- Symptom checkers [A1]. May be devices: software that outputs "a subset of those medical conditions that match the input symptoms"; "Software that indicates the likelihood of a match". Unlikely: "only reference information about the conditions listed"; "only signposts the user to suitable care e.g. see your GP". Class: "class I unless considered to 'allow direct diagnosis', in which case they will be class IIa." And: "For devices intended to be used by lay users, provision of an indicative diagnosis may be enough to imply that the device is allowing direct diagnosis."
- Calculators [A2]. "Simple scores: points given for listed symptoms ... simple addition of the integer scores ... can be easily verified" are "unlikely to be devices". But: "Calculators for 'educational purposes only' do not need to be able to perform the calculation but can provide examples. Providing the calculation is likely to qualify the tool as a device." Judge by "the intended user's numeracy level". Trigger words: "Equation, Risk score, Formula, Algorithm".
- Blood results [A p13 to p15]. Software that "gives information about a condition or disease from results generated by an IVD", results "entered manually by the user", may be a device where it is intended to diagnose or "calculate clinical risk". Note 1 [A p14]: where the lab results are historical and unrelated to the software, the software is a general medical device, not an IVD.
- Class and duties [A p27]: Rule 12 "All other active devices are class I"; Rule 10 direct diagnosis is Class IIa. "While compliance of class I devices is based on self-declaration by the manufacturer, all other UKCA marked devices require use of an UK approved body". "All devices placed on the Great Britain market must be registered with MHRA." "Clinical data is required for all medical devices". Clinical evaluation is an essential requirement [A p28, 6a].
- Free apps are caught too [A p7]: the rules apply "to products that have been 'placed on the market' rather than sold", including freeware.

### 1.2 Traffic-light table (first cut; penalties, costs and comparables follow below)

| Feature | Light | Why (source) |
|---|---|---|
| (a) "Likelihood of PCOS: 72%" or any personal score for a condition | **RED: medical device.** Likely Class IIa for a lay-user app, because an "indicative diagnosis" to a lay user "may be enough" for direct diagnosis | [A p5] names "individual percentage risk score"; [A1] "indicates the likelihood of a match"; [A p20]; [A p27] |
| (b) "Your symptoms match 2 of the 3 features doctors look for" (Rotterdam) | **RED / dark amber.** It matches her entries to one named condition and gives a result. It is the "simple score" in form, but its purpose is diagnosis of a specific disease and it "provides the calculation" | [A1] "subset of conditions that match"; [A2] "Providing the calculation is likely to qualify the tool as a device"; [A p12] automated reasoning |
| (c) Published criteria shown as general education, next to her records, no calculation, no ticks driven by her data | **GREEN, with care.** Reference information and patient education are not a medical purpose. Risk rises if the layout does the matching for her (ticks, highlights, "you have this") | [A p10] "Patient medical education"; [A1] "only reference information"; [A2] educational calculators "can provide examples" |
| (d) Pre-appointment summary that organises what she recorded | **GREEN.** Replaces a written diary for the doctor | [A p21] diary wording; [A p10] "stores or transmits medical data without change" |
| (e) "Pain was 7 or above on 9 of 28 days" | **GREEN / light amber.** A count of her own entries, easily checked. The warning is "features that enhance the data presented may bring it into the remit". Keep to counts, dates, min/max/average. No "worsening", "abnormal", "suggests" | [A p21]; [A2] simple, verifiable arithmetic; [A p12] |
| (f) Flag a typed-in blood result as outside the lab's range | **AMBER.** Showing the lab's own printed range and her number side by side is display. An app-generated "high/abnormal" flag, or the app supplying its own ranges, starts to "give information about a condition from IVD results" | [A p15]; [A p14 note 1]; [A p12] "interprets data" |

**Design rule that falls out of this:** the app may count, sort, chart and repeat what she typed. It must not match her to a condition, rank, score, predict or tell her what a result means.

### 1.3 MHRA's newest worked test (2025, updated July 2026): "medical purpose + low functionality = not a device"

Source **[C]**: MHRA, "Digital mental health technology: device characterisation, regulatory qualification and classification", 54 pages, page last updated 29 July 2026. https://www.gov.uk/government/publications/digital-mental-health-technology-qualification-and-classification (PDF: https://assets.publishing.service.gov.uk/media/6a68c3490825cc51a6c37c1d/Digital_mental_health_technology_device_characterisation__regulatory_qualification_and_classification.pdf). It is written for mental health apps, not gynaecology. It is still the clearest current MHRA statement of how it splits a diary from a device, and it rests on the same apps guidance [A]. A solicitor should confirm it reads across.

- [C p19, Figure 4]: "Medical purpose + low functionality = not SaMD. Medical purpose + high functionality = SaMD."
- Low functionality is only: "A. Stores data / information without change. B. Communicates data / information without change or prioritisation. C. Processes user instruction to show fixed content in a similar manner to a user choosing a chapter in a digital book. D. Processes data / information with an easily verifiable calculation / algorithm (Note 1)".
- High functionality: "E. Processes user instruction with an interactive and / or personalised output. F. Processes data / information with a calculation / algorithm that is not easily verifiable. G. Processes data / information using AI".
- Worked example, Function 15: "Digital diary and presenting data graphically", scores over time on a graph = **Low**.
- Worked example, Function 16: the same diary and graph "with a red flag for any results that fall above the standard deviation of the average" = **High**. So a diary plus an automatic flag crosses the line.
- Note 1 [C p20]: "easily verifiable" only counts if all six are met: the user is told what the tool is for and its limits; how it was developed; how it works in words she understands; it is presented so she can check it; there is signposting; and "User studies have been undertaken and provide evidence that a typical user ... can reliably detect whether a score is incorrect and check it, without additional aids such as a calculator".
- Inferred purpose [C, Example 6]: a product sold as wellbeing but promoted on the maker's social media for a condition is treated as having a medical purpose. The maker must regulate it or "remove any inferences".
- App stores [C p43]: the stores "have a category for UK but do not separate the market into GB and NI, therefore ... your medical device needs to be compliant with both GB and NI regulations". Northern Ireland follows EU MDR, where software giving information for diagnostic decisions is Class IIa or higher (Rule 11; **the Rule 11 text itself NOT VERIFIED this session**).

**What this means for (b), (e) and (f):**
- (e) Counts and simple charts of her own entries are tasks A and D: low. Keep every number checkable by tapping through to the entries behind it.
- (b) A "you match N of 3" result is a personalised output about one named disease. Even if the sum is simple, MHRA's Note 1 demands user studies before a maker can rely on "easily verifiable", and [A1] still lists "indicates the likelihood of a match" and "subset of conditions that match" as device features. Treat as a device unless a solicitor and MHRA say otherwise.
- (f) An automatic flag is the Function 16 pattern. Showing "your result: 3.1; range printed on your lab report: 0.5 to 2.6" with both numbers typed by her is storage and display. The app deciding "high" is a processing step. Safer: no colour, no flag; let her tick "my lab marked this as outside its range".

### 1.4 If the owner still wants the score: what it would take

- Register with MHRA **before** placing on the GB market. Fee from 1 April 2026: "£300 per year, per Level 2 GMDN Category" (was a one-off fee). Source: https://www.gov.uk/guidance/register-medical-devices-to-place-on-the-market (updated 11 November 2026). A manufacturer outside the UK must appoint "a single UK Responsible Person"; a UK-based maker registers itself.
- Class I: self-declaration by the maker. Class IIa and above: a UK approved body (or EU notified body for CE) must assess [A p27]. For a lay-user score, expect IIa (see 1.2).
- For any class: clinical evaluation [A p28 6a]; software "validated according to the state of the art" covering lifecycle, risk management, validation [A p29 12.1a]; labelling [A p36]; post-market surveillance and incident reporting to MHRA [A p30]. Standards MHRA lists: EN ISO 13485 (quality system), EN 62304 (software lifecycle), EN ISO 14971 (risk), EN 62366 (usability) [A p38].
- Post-market surveillance rules were strengthened by regulations in force 16 June 2025. Source: https://www.gov.uk/government/publications/implementation-of-the-future-regulation-of-medical-devices/implementation-of-the-future-regulations (updated 12 March 2026).
- Cost and time for approved-body assessment: **no official figure found. NOT VERIFIED.** The only official cost found is the £300 per year MHRA registration fee. Approved bodies are commercial and quote privately. Ask a regulatory consultant for a quote; do not rely on any figure in this file.
- Reform still moving: government confirmed on 21 October 2026 it will keep accepting CE-marked devices "on a long-term basis" (https://www.gov.uk/government/news/government-confirms-indefinite-recognition-of-ce-marked-medical-devices). A pre-market statutory instrument (draft Medical Devices (Amendment) Regulations 2026) is planned and "will follow in 2026"; I found no evidence it is in force. MHRA's software roadmap says it intends software classification "more closely aligned to" the IMDRF risk framework, which would tend to raise classes for diagnostic software (https://www.gov.uk/government/publications/software-and-ai-as-a-medical-device-change-programme/software-and-ai-as-a-medical-device-change-programme-roadmap, page dated 14 June 2023). The government has said MHRA will consult on a new qualification and classification approach, including "clearer carve-outs" for general wellbeing software, "by Spring 2027" (search result summary of the Government Response to the National Commission on the Regulation of AI in Healthcare; **document itself not opened: NOT VERIFIED**).

### 1.5 The "jail" question: what the law actually says

- Today the criminal offence runs through the **Consumer Protection Act 1987, section 12**. MHRA: "Breaching an enforcement notice or the UK Medical Devices Regulations 2002 is an offence", with liability to "imprisonment up to 6 months, or a fine, or both". MHRA also says the Medicines and Medical Devices Act 2021's own offence for breaching the Regulations "is not yet in force", so section 12 continues to apply. Source: https://www.gov.uk/government/publications/report-a-non-compliant-medical-device-enforcement-process/how-mhra-ensures-the-safety-and-quality-of-medical-devices (updated 17 May 2024).
- CPA 1987 s12(5): "liable on summary conviction to imprisonment for a term not exceeding six months or to a fine not exceeding level 5 on the standard scale or to both". Source: https://www.legislation.gov.uk/ukpga/1987/43/section/12 . (Whether the level 5 fine is now unlimited in England and Wales: **NOT VERIFIED**.)
- Medicines and Medical Devices Act 2021, in force since 26 May 2021 (SI 2021/610, https://www.legislation.gov.uk/uksi/2021/610/made): MHRA can serve compliance notices (s21), suspension notices up to 6 months (s22), safety notices including recall (s23), information notices (s24). Breaching a notice is an offence: England and Wales "imprisonment for a term not exceeding 51 weeks, to a fine or to both" (s28). Due diligence is a defence (s29). **Directors are personally liable** where the offence is committed with their "consent or connivance" or "neglect" (s30). Civil sanctions (s31, Schedule 2) are **not yet commenced**. Source: https://www.legislation.gov.uk/ukpga/2021/3/part/4/chapter/3
- The future offence (regs 60A to 60C, to be inserted by Schedule 3 of the 2021 Act) carries the same 51 weeks / fine and the same director liability, but is shown as prospective. Source: https://www.legislation.gov.uk/ukpga/2021/3/schedule/3
- How MHRA behaves in practice (same MHRA page): it usually contacts the maker first and gives guidance; enforcement powers are considered "If you fail to co-operate with our requests and continue to place a non-compliant product on the market", or where there is serious risk.
- Plain reading: prison is legally possible (up to 6 months) for placing an unmarked, unregistered device on the market, and it reaches a director personally. The realistic first step is an MHRA letter and a demand to remove the feature or the app. Other real costs: Apple can remove the app (section 4), the ASA can rule against the ads (section 5), and civil claims are possible if a wrong score delays someone's care (section 7). I found no published UK prosecution of a consumer health app maker; **absence of cases NOT VERIFIED** (I did not search court records).

### 1.6 What happened to comparable products

| Product | What it does | Status found | Source |
|---|---|---|---|
| Natural Cycles | Contraception from temperature | CE-marked Class IIb medical device. ASA ruling 29 Aug 2018 against "highly accurate contraceptive app" and "clinically tested alternative to birth control methods": misleading | CAP advice: https://www.asa.org.uk/advice-online/contraceptives-general.html ; class per NICE MIB244 and the maker's help page (both returned 403 to me: class **NOT VERIFIED** at source, seen in search results only) |
| Flo | Period tracker with a US "Symptom Checker" for PCOS, endometriosis etc. | UK App Store listing (seller "FLO HEALTH UK LIMITED", rated 13+) says it "does not provide medical advice, diagnosis, or treatment" and features are "for informational and educational purposes only". Search results state Flo's own page says the Symptom Checker is not available in the UK or EU/EEA; that page timed out for me: **NOT VERIFIED** | https://apps.apple.com/gb/app/flo-cycle-period-tracker/id1038369065 ; https://flo.health/product-tour/symptom-checker (timed out) |
| Ada | AI symptom assessment | Search results: enterprise product certified Class IIa under EU MDR in December 2022; consumer app described by Ada as Class I with IIa pending. Ada's page returned 404: **NOT VERIFIED** | search only |
| Endo-App (Germany) | Endometriosis self-management | Maker's site shows "CE Medizinprodukt", calls it "eine zertifizierte Digitale Gesundheitsanwendung (DiGA)", "App-auf-Rezept", by Endo Health GmbH. Class and permanent listing **NOT VERIFIED** (BfArM directory needs a browser) | https://endometriose.app/ |
| Clue Birth Control | Contraception feature | US FDA clearance reported 2021 (search result only): **NOT VERIFIED** | search only |

The pattern: every product that tells a woman something about her own body's state (fertile today, likely condition) is a registered device, or withholds that feature from the UK. The big tracker that stays unregistered in the UK does it by keeping the condition-matching feature out of the UK.

## 2. Data protection

### 2.1 What the sources say

- **ICO review of period and fertility apps.** Reviewed in 2023, reported 8 February 2024. Outcome: "no serious compliance issues or evidence of harms were identified in this review". Four tips to app developers: be transparent ("concise, clear and easily accessible"); consent must be "explicit, unambiguous and involve a clear action to opt-in", no pre-ticked boxes, easy to withdraw; pick a lawful basis for each use ("You must not adopt a one-size-fits-all approach"); the developer is the controller and "is responsible for complying with data protection law". https://ico.org.uk/about-the-ico/media-centre/news-and-blogs/2024/02/ico-urges-all-app-developers-to-prioritise-privacy/
- **Explicit consent (Art 9(2)(a)).** ICO: the law "doesn't define 'explicit consent'". It must be confirmed "in a clear statement (whether oral or written)", must name the kind of special category data, and should be "separate from any other consents you're seeking". https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/lawful-basis/special-category-data/what-are-the-conditions-for-processing/
- **How to ask and record.** Name the controller; state purposes; say she can withdraw and how; keep it apart from the terms; unticked box or button. Records must show who, when, what she was told (the versioned wording), how, and whether and when she withdrew. Withdrawal: "It shall be as easy to withdraw as to give consent", with no detriment. ICO suggests refreshing consent every two years as a default. (ICO notes this page is under review after the Data (Use and Access) Act.) https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/lawful-basis/consent/how-should-we-obtain-record-and-manage-consent/
- **DPIA.** Must be done "prior to the processing". Always required for processing "on a large scale of special categories of data". Innovative technology (including AI) plus another risk factor also triggers it. https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/accountability-and-governance/data-protection-impact-assessments-dpias/when-do-we-need-to-do-a-dpia/
- **ICO fee.** Tier 1 (turnover up to £632,000 or 10 or fewer staff): **£52** a year. Tier 2: £78. Tier 3: £3,763. £5 off by direct debit. https://ico.org.uk/for-organisations/data-protection-fee/data-protection-fee/ . Penalty for not paying "up to £4,350" (search result of an ICO page; **penalty page not opened: NOT VERIFIED**).
- **Breach.** Report to the ICO "not later than 72 hours after becoming aware of it"; tell the people affected "without undue delay" if high risk; "record all breaches"; a processor must tell the controller "without undue delay". https://ico.org.uk/for-organisations/report-a-breach/personal-data-breach/personal-data-breaches-a-guide/
- **Transfers to the US.** A transfer outside the UK needs adequacy or a safeguard (IDTA or the UK Addendum) plus a transfer risk assessment. https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/international-transfers/international-transfers-a-guide/ (15 January 2026). The UK-US data bridge (from 12 October 2023) covers only US firms that are active on the Data Privacy Framework list **and** signed up to the "UK Extension". The DPF already treats "medical or health conditions" as sensitive. Check each provider at dataprivacyframework.gov. https://www.gov.uk/government/publications/uk-us-data-bridge-supporting-documents/uk-us-data-bridge-factsheet-for-uk-organisations . Whether Render, Resend and Supabase are on that list: **NOT VERIFIED** (not checked this session).
- **Children.** UK GDPR Art 8: online-service consent is valid from "at least 13 years old". New paragraphs 2A and 2B (inserted 29 April 2026 by the Children's Wellbeing and Schools Act 2026) let ministers raise that age by regulations, between 13 and 16. https://www.legislation.gov.uk/eur/2016/679/article/8 . The Children's code covers services "likely to be accessed by children" under 18, "even if it's not aimed at them". https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/introduction-to-the-childrens-code/
- **Data (Use and Access) Act 2025.** ICO page updated 19 June 2026: "all data protection provisions" are now in force. Changes that touch this app: (1) a **complaints procedure is now a duty**: give people a way to complain (for example an electronic form), acknowledge within 30 days, respond "without undue delay"; (2) subject access needs only "reasonable and proportionate searches"; (3) services likely to be used by children must take their needs into account, now "explicitly required"; (4) some cookies and similar tech "for statistical purposes" can run without consent; (5) the transfer test is reworded. Automated-decision relaxations do **not** cover special category data. https://ico.org.uk/about-the-ico/what-we-do/legislation-we-cover/data-use-and-access-act-2025/the-data-use-and-access-act-2025-what-does-it-mean-for-organisations/ . PECR fine increase to UK GDPR levels: **NOT VERIFIED** (not on the page read).
- **PECR: analytics.** The statistical-purposes exception needs all of: "the sole purpose ... is collecting information" for statistics, "with a view to making improvements to the service"; "clear and comprehensive information"; a "'simple and free' means to object"; and no sharing except with someone helping improve the service. It applies to services "such as a website or an app". If the analytics involve personal data, UK GDPR still applies. https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/guidance-on-the-use-of-storage-and-access-technologies/what-are-the-exceptions/ (guidance finalised 29 April 2026).
- **PECR: marketing email.** "You must not send marketing emails or texts to individuals without specific consent." Soft opt-in only for an existing customer who bought or negotiated to buy, with an opt-out at collection and in every message. https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/guide-to-pecr/electronic-and-telephone-marketing/electronic-mail-marketing/ . Push notifications: not covered on the page read; **NOT VERIFIED**. Local reminders she sets herself are not marketing on a plain reading.

### 2.2 Where this disagrees with the current DPIA and privacy page

1. **A PCOS score would make both documents false.** DPIA section 2: "It never diagnoses, scores risk or suggests treatment." Privacy page: "it never tells you what condition you might have". Terms: "It doesn't diagnose conditions". A score also adds profiling of health data, which the DPIA says does not happen.
2. **Blood test and hormone results are not listed.** The privacy page's "What we store" and the DPIA table list symptoms, period days, medicines, history, appointments, notes. Lab results are a new kind of health data: add them to both, and to the consent wording (which means bumping `CONSENT_VERSION`).
3. **Privacy page presents Groq and Mixpanel as live.** The DPIA says both are off at launch. The page should match what the build does. If Mixpanel is switched on, either get consent or meet every condition of the statistical exception, including a simple way to object.
4. **No complaints procedure.** The page says "Email us and we will answer within one month". The 2025 Act now requires a complaints route with acknowledgement within 30 days. Add a short "How to complain to us" paragraph and keep a log.
5. **Age 16 and the Children's code.** The app admits 16 and 17 year olds. They are children under the code. The DPIA does not assess the code's standards. Either assess them, or set the age at 18. Self-declared age is the only check; a solicitor should say if that is enough for health data.
6. **Withdrawal of consent.** Today the only way is to delete the account. ICO wants withdrawal as easy as giving. Deleting may be defensible because the app cannot work without the records, but say so plainly on the consent screen and offer export first.
7. **Transfers.** The DPIA correctly says the US sentence on the privacy page is only true once agreements are accepted. Add: check each US provider is on the DPF list with the UK Extension, or use the UK Addendum plus a transfer risk assessment.
8. **Consent refresh.** Nothing sets a review date. ICO suggests two years.
9. **Photos of real women** (section 6) are not personal data of users, but if user photos or testimonials are ever shown, that is new processing for the DPIA.

## 3. "Patient record" rules

- **Is the app's data an NHS health record? No, on what I read.** It is her own diary, held by a private company at her request. MHRA draws the same line: "An electronic patient record that simply replaces a patient's paper file does not meet the definition of a medical device" [A p10], and a diary "that can be used when consulting with the patient's doctor" is unlikely to be a device [A p21]. The NHS record rules below bite only if the app is sold to, or plugged into, the NHS. The statutory definition of "health record" (Data Protection Act 2018 s205, Access to Health Records Act 1990): **not opened, NOT VERIFIED**.
- **When a GP receives the PDF.** It becomes information the GP holds, and the GP's own duties apply (confidentiality, record keeping). That is the practice's responsibility, not the app's. Rules on what a GP must file: **NOT VERIFIED**. Design consequence: make the PDF honest about what it is. Put "Recorded by the patient in Zeeba Health. Not a clinical record. Not checked by a clinician." and the date range on every page.
- **Common-law duty of confidentiality.** NHS England: the duty "arises when one person discloses information to another" where the recipient can reasonably be expected to keep it in confidence. It "will typically exist between" medical professionals and patients. Exceptions: public domain, consent, legal requirement, statutory power, public interest. https://www.england.nhs.uk/long-read/confidentiality-policy/ . Whether an app company owes this duty to its users is a legal question (likely yes, since she gives health information expecting privacy): **solicitor**.
- **Sharing a report link with a clinician: safeguards.** No single official rule found for this; these follow from the consent, minimisation and breach rules in section 2: she starts every share herself; show her exactly what will be shared first; links that expire and can be revoked; a link no search engine can find or guess; a passcode sent separately; no health details in the email or message carrying the link; log each access so she can see it; never email the PDF from the server to a third party on her say-so without confirming the address. The current build shares a PDF from her phone, which avoids most of this. A hosted link is new processing: update the DPIA and privacy page first.
- **If the owner later wants NHS adoption:**
  - **DTAC.** "An assessment framework for care commissioners and providers to use when assuring digital health technology". Five areas: clinical safety, data protection, technical security, interoperability, usability and accessibility. Revised form dated February 2026; "The previous version of the DTAC form should not be used from 6 April 2026 onwards." It "applies alongside, but does not replace, other required approvals" such as device certification or ICO registration. https://digital.nhs.uk/services/digital-technology-assessment-criteria-dtac . NHS guidance for developers: "Although not legally required, it's an essential activity." https://www.digitalregulations.innovation.nhs.uk/regulations-and-guidance-for-developers/all-developers-guidance/using-the-digital-technology-assessment-criteria-dtac/
  - **DCB0129** (clinical risk management for makers of health IT). Published "under section 250 of the Health and Social Care Act 2012". Applies to organisations "responsible for the development and maintenance of Health IT Systems". Current release is the 2018 update; "NHS England has started a review of digital clinical standards DCB0129 and DCB0160". https://digital.nhs.uk/data-and-information/information-standards/governance/latest-activity/standards-and-collections/dcb0129-clinical-risk-management-its-application-in-the-manufacture-of-health-it-systems . The detail (a named Clinical Safety Officer who is a registered clinician, hazard log, safety case): **NOT VERIFIED** (not on the page read). DCB0160 is the matching standard for the NHS body that deploys.
  - **NICE Evidence Standards Framework**: page returned 403. **NOT VERIFIED.**
  - **NHS App integration**: **NOT VERIFIED** (not researched).
  - These are for selling to the NHS. None is needed to launch a consumer app.

## 4. App Store and Google Play

Apple source: https://developer.apple.com/app-store/review/guidelines/ (read 13 November 2026; first 100,000 characters).

- **1.4.1**: "Medical apps that could provide inaccurate data or information, or that could be used for diagnosing or treating patients may be reviewed with greater scrutiny." "Apps should remind users to check with a doctor in addition to using the app and before making medical decisions. If your medical app has received regulatory clearance, please submit a link to that documentation with your app." A PCOS score invites exactly this scrutiny and the request for clearance.
- **2.3**: metadata must "accurately reflect the app's core experience". 2.3.1(a): marketing "in a misleading way ... whether within or outside of the App Store, is grounds for removal". 2.3.7: subtitles must not "make unverifiable product claims". The app has already had one 2.3 rejection, so keep the store text and the app identical.
- **5.1.1(i)**: privacy policy linked in App Store Connect and in the app, covering what is collected, uses, third parties, retention and deletion. **5.1.1(v)**: "If your app supports account creation, you must also offer account deletion within the app." The app has this.
- **5.1.1(ix)** concerns apps in highly regulated fields (exact wording not captured in my read). The DPIA notes the App Store record sits on a coworker's team: check this guideline's wording about which legal entity must submit.
- **5.1.3(i)**: health data may not be used or disclosed "for advertising, marketing, or other use-based data mining purposes other than improving health management, or for the purpose of health research, and then only with permission". **5.1.3(ii)**: apps "may not store personal health information in iCloud". **5.1.2(vi)**: HealthKit data never for marketing or advertising. (The old "27.x HealthKit" numbering no longer exists; it is now 5.1.3.)
- **5.1.4**: apps that collect personal information from a minor "must comply with all applicable children's privacy statutes".
- **3.1.2**: subscriptions must give ongoing value and last at least seven days.
- **App Privacy labels** (https://developer.apple.com/app-store/app-privacy-details/): declare "Health and medical data, including ... any other user provided health or medical data". "Sensitive Info" includes "pregnancy or childbirth information". Declare even if "solely for the purpose of app functionality". Include "the practices of third-party partners whose code you integrate". "You're responsible for keeping your responses accurate and up to date."
- **Google Play** (https://support.google.com/googleplay/android-developer/answer/16679511): complete the Health apps declaration in Play Console. Device apps must "provide proof of approval, clearance or certification". Non-device health apps need a disclaimer in the description that the app is "not a medical device and does not diagnose, treat, cure, or prevent any medical condition" and must remind users to "consult a healthcare professional for medical advice, diagnosis, or treatment". Privacy policy on a public, non-PDF URL and in the app.

## 5. Advertising, claims, subscriptions

CAP Code section 12: https://www.asa.org.uk/type/non_broadcast/code_section/12.html

- **12.1**: "Objective claims must be backed by evidence, if relevant consisting of trials conducted on people." "Medicinal or medical claims and indications may be made for a medicinal product that is licensed by the MHRA ... or for a medical device with the applicable conformity marking." So an unmarked app may not make medical claims at all.
- **12.2**: "Marketers must not discourage essential treatment for conditions for which medical supervision should be sought." They "must not offer specific advice on, diagnosis of or treatment for such conditions unless ... conducted under the supervision of a suitably qualified health professional."
- **12.3**: encourage independent medical advice. **12.5**: no claims "that might lead to a mistaken diagnosis". **12.6**: do not falsely claim a product can "prevent or treat disease".
- **What an unregistered app may not say**: diagnose, detect, screen, predict, "find out if you have PCOS", "risk of", "symptom checker", "clinically proven". These are also MHRA's trigger words [A p11, p20]. **May say**: record, track, log, chart, organise, export, "bring a clear record to your appointment", "in your own words".
- **Testimonials** (https://www.asa.org.uk/advice-online/testimonials-and-endorsements.html): hold evidence each is genuine plus contact details (3.47); get permission (3.50); claims inside a testimonial "must not mislead" (3.49). MHRA adds that testimonials repeated in product literature are "implied claims by the manufacturer" [A p11]. So "this app got me diagnosed with endo" on the website is a medical claim by Zeeba. Safe testimonial: "My GP read the whole summary in two minutes."
- **Before and after**: no specific rule found; **NOT VERIFIED**. A before/after about symptoms would be an efficacy claim needing evidence (12.1).
- **NHS name and logo**: "The NHS logo is protected by law. It is a UK trade mark owned by the Secretary of State for Health and Social Care", and also by copyright. https://www.england.nhs.uk/nhsidentity/identity-guidelines/nhs-logo/ . Do not use the logo, NHS blue lozenge look-alikes, or wording like "NHS approved". Plain factual text such as "what to say to your GP" is different. Exact limits on using the letters "NHS" in copy: **NOT VERIFIED**.
- **Natural Cycles ASA ruling, 29 August 2018**: "highly accurate" and "clinically tested alternative" were misleading even for a certified device. CAP adds that contraceptives that are devices "should be properly certified and registered before they are advertised". https://www.asa.org.uk/advice-online/contraceptives-general.html
- **Subscriptions (DMCC Act 2024).** Draft "Consumer Subscription Contracts (Cancellation and Information) Regulations 2026", shown on legislation.gov.uk as still a **draft** needing approval by both Houses, state: "These Regulations come into force on 1st January 2027." They cover an initial and renewal cooling-off period, refunds within 14 days, reminder notices "in writing on a durable medium", a right to end the contract, and clear plain-language information. https://www.legislation.gov.uk/ukdsi/2026/9780348287912 . The CMA said in October 2026 the regime starts "in January" (search result of https://competitionandmarkets.blog.gov.uk/2026/10/14/direct-consumer-enforcement-18-months-on/ ; page not opened). How this fits with Apple handling billing and cancellation: **solicitor**. This matters only when the paid plan is switched on.

## 6. Photographs of real women in a health app

- **Unsplash licence** (https://unsplash.com/license): free for "Commercial and non-commercial purposes", no permission needed. The licence page says nothing about people. Unsplash's help article (https://help.unsplash.com/en/articles/2612329-can-i-use-photos-with-brands-logos-trademarks-or-people-in-them): "there is no reasonable way for us to monitor all images"; "We cannot make any guarantees about the scope of permitted uses"; recognisable people "have the right to object to their name, image or likeness being used without approval"; it suggests you "reach out to the contributor to clarify whether they have a model or property release". **So Unsplash gives a copyright licence only. It does not give you the woman's permission.**
- **Pexels licence** (https://www.pexels.com/license/): "Identifiable people may not appear in a bad light or in a way that is offensive." "Don't imply endorsement of your product by people or brands on the imagery." Pexels terms (https://www.pexels.com/terms-of-service/): "We do not warrant that any consents or licenses have been obtained"; responsibility "rests solely and exclusively with you"; you may not use content featuring a recognisable person to portray someone "as suffering from, or medicating for, a physical or mental ailment", nor suggest a depicted person "endorses or is affiliated with you". **A recognisable Pexels face beside "living with endometriosis" breaks the Pexels terms.**
- **Why it matters here.** In an app for PCOS and endometriosis, any identifiable woman on screen reads as "a woman with this condition" or "a woman who uses this app". That is a health statement about a real person (special category data in spirit, and possibly in law) and an implied endorsement. Passing off, defamation and data-protection-in-images law: **not researched, NOT VERIFIED: solicitor**. ASA position on "posed by model" captions: **NOT VERIFIED** (the CAP pages I tried returned 404).
- **Safe routes, safest first:**
  1. No identifiable faces: hands, backs, silhouettes, objects, illustration, Wren.
  2. Commissioned shoot with a signed model release that names health-app use and conditions like endometriosis and PCOS. Keep the release.
  3. Paid stock (not Unsplash or Pexels) where the listing states a model release exists **and** the licence's sensitive-use clause allows health contexts, often on condition of a "posed by model" caption. Each paid library's terms must be read before buying: **NOT VERIFIED here**.
  4. Real users, with written consent that is specific, can be withdrawn, and is logged like any other consent (section 2).
- **Do not**: put a free-stock face next to a quote, a name, a condition, or a "members like you" line. Do not invent a testimonial around a stock photo (CAP 3.47: testimonials must be genuine).

## 7. Online safety, equality, liability

- **Online Safety Act.** Applies to "user-to user-services and search services", even if based abroad. In-scope services must do an illegal content risk assessment and a children's access assessment. Fines "up to 10% of your qualifying worldwide revenue, or £18 million, whichever is greater". https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/guide-for-services . Today the app has no user-to-user feature (Friends is off, no community), so on a plain reading it is out of scope. Any forum, comments, shared stories, or Friends switched back on brings it in: use Ofcom's "Check if the Online Safety Act applies to you" tool first. Exemptions list: **NOT VERIFIED**.
- **Accessibility.** The public sector regulations (WCAG 2.2 AA plus an accessibility statement) bind public bodies, not private apps. But: "All UK service providers have a legal obligation to make reasonable adjustments under the Equality Act 2010." https://www.gov.uk/guidance/accessibility-requirements-for-public-sector-websites-and-apps . WCAG 2.2 AA is the sensible target and is what DTAC's usability area will look at later. Whether a court treats WCAG as the benchmark for a private app: **NOT VERIFIED**.
- **"For women only".** Equality Act 2010, Schedule 3 paragraph 27: a single-sex service is allowed where a listed condition applies, for example "only persons of that sex have need of the service", and the limit is "a proportionate means of achieving a legitimate aim". Paragraph 28 covers gender reassignment on the same proportionality test. https://www.legislation.gov.uk/ukpga/2010/15/schedule/3/part/7 . Practical reading: the app does not need to exclude anyone. Describe it by the health need, not by who may enter: "for women and anyone with periods, pelvic pain, PCOS or endometriosis". Do not block sign-up by sex or gender. That avoids needing the exception at all. **Solicitor** if the owner wants a hard women-only rule.
- **Disclaimers: what they can and cannot do.**
  - Cannot exclude liability for death or personal injury from negligence: "A trader cannot by a term of a consumer contract or by a consumer notice exclude or restrict liability" for it; and personal injury "includes any disease and any impairment of physical or mental condition" (Consumer Rights Act 2015 s65). https://www.legislation.gov.uk/ukpga/2015/15/section/65
  - Cannot exclude the digital content rights: satisfactory quality (s34), fit for purpose (s35), as described (s36) (CRA 2015 s47). https://www.legislation.gov.uk/ukpga/2015/15/section/47 . The current Terms already carve out both, which matches.
  - Cannot turn a device into a non-device: MHRA says general disclaimers "are not acceptable if medical claims are made or implied elsewhere" [A p11].
  - Can: set honest expectations ("this is your record, not medical advice"), which supports the app's real, non-medical purpose and meets Apple 1.4.1 and Google's disclaimer rule.
  - UCTA 1977 (business contracts) and the Consumer Protection Act 1987 Part 1 (strict product liability, and whether software counts as a product): **not opened, NOT VERIFIED**.
- **Clinical negligence.** The app gives no clinical service, so the classic doctor-patient duty does not fit. The realistic claim is ordinary negligence or a CRA quality claim if the app loses or garbles her record, or shows a wrong count that she or her doctor relies on. A score or flag would greatly widen this, since she would be relying on the app's judgement. Case law: **NOT VERIFIED: solicitor**.
- **Insurance.** No primary source read. Ask a broker about professional indemnity, cyber and (if it ever becomes a device) product liability cover. **NOT VERIFIED.**

## 8. Rules for the designers, and questions for a solicitor

### 8.1 Rules for the designers

| # | Do / Don't | Source |
|---|---|---|
| 1 | **Don't** show any score, percentage, likelihood, risk level or "match" for PCOS, endometriosis or any condition | [A p5], [A p20], [A1] |
| 2 | **Don't** tick, highlight or count published diagnostic criteria against her own entries ("you meet 2 of 3") | [A1], [A2] "Providing the calculation is likely to qualify the tool as a device" |
| 3 | **Do** offer the published criteria as a plain reading page, the same for every user, reached like a chapter in a book. Keep it on a separate screen from her data. Name the source and date | [A p10] patient education; [C] task C fixed content |
| 4 | **Do** show counts, dates, min, max and simple averages of what she entered: "Pain 7 or above on 9 of 28 days" | [A p21]; [C] Function 15 |
| 5 | **Do** make every number tappable through to the entries behind it, with labelled axes and units | [C] Note 1 and Example 13 |
| 6 | **Don't** add automatic flags, red/amber/green, "abnormal", "worsening", "above your average", trend arrows with meaning, or alerts | [C] Function 16 = high functionality; [A p21] "features that enhance the data" |
| 7 | **Do** for blood results: show her number and the range she copied from her lab report, side by side, plain text. **Don't** let the app supply ranges or decide "high" or "low". Offer a tick box "my lab marked this outside its range" | [A p15]; [C] Function 16 |
| 8 | **Don't** use: diagnose, detect, screen, predict, risk of, symptom checker, triage, assessment, clinically proven, treats, reduces pain. In the app, the store listing, the website and social posts | [A p11, p20, p22], [A1] trigger words; CAP 12.1 |
| 9 | **Do** use: record, log, track, chart, count, organise, summarise, export, "for your appointment" | [A p21]; [A p10] |
| 10 | **Do** keep "see a doctor" prompts general and the same for everyone (999/111 wording). **Don't** make them depend on her data in a way that ranks urgency | [A p20] "general recommendations to seek further advice"; [A1] "only signposts" vs "filters by red flag" |
| 11 | **Don't** rely on "not a medical device" small print to permit a feature. It does not work | [A p11] |
| 12 | **Do** show "Talk to a doctor before making medical decisions. Zeeba is your record, not medical advice." in onboarding, on the report and in the store text | Apple 1.4.1; Google Play health policy |
| 13 | **Do** label every PDF page: recorded by the patient, date range, not a clinical record, not checked by a clinician | [A p21] diary; section 3 |
| 14 | **Do** ask for health-data consent on its own screen, with a clear statement she actively agrees to, naming the kinds of data (now including blood and hormone results), who the controller is, and how to withdraw. No pre-ticked box. Not bundled with the terms | ICO explicit consent and consent pages (section 2.1) |
| 15 | **Do** make leaving as easy as joining: export, then delete, both in Profile, with no dark patterns | ICO "as easy to withdraw as to give"; Apple 5.1.1(v) |
| 16 | **Do** add a "Make a complaint" route in Profile and on the privacy page; acknowledge within 30 days | Data (Use and Access) Act 2025, ICO summary |
| 17 | **Don't** ship any analytics, SDK or tracker without either consent or all the statistical-exception conditions, including a simple way to object. Never send health entries to analytics | ICO storage and access guidance; Apple 5.1.3(i) |
| 18 | **Do** keep the privacy page, App Privacy label and Google declaration identical to what the build really does, every release | Apple 2.3, privacy details page; ICO transparency tip |
| 19 | **Don't** use the NHS logo, NHS-style lozenge or "NHS approved" | NHS identity guidelines |
| 20 | **Don't** show an identifiable woman from free stock (Unsplash, Pexels) anywhere near condition names, quotes or "women like you" | Pexels terms s5; Unsplash releases article |
| 21 | **Do** prefer illustration, Wren, hands, objects, or commissioned photos with a signed release naming health-app use | section 6 |
| 22 | **Don't** publish testimonials that say the app found, confirmed or predicted a condition. Keep proof and permission for every testimonial | [A p11]; CAP 3.47, 3.49, 3.50 |
| 23 | **Do** describe the audience by need ("anyone with periods, pelvic pain, PCOS or endometriosis"), and don't gate sign-up by sex | Equality Act 2010 Sch 3 paras 27, 28 |
| 24 | **Do** design to WCAG 2.2 AA: contrast, text size, screen reader labels, no colour-only meaning (which also fits rule 6) | gov.uk accessibility guidance; Equality Act reasonable adjustments |
| 25 | **Don't** add comments, forums, shared stories or Friends without first running Ofcom's scope check | Ofcom guide for services |

### 8.2 Questions for a solicitor (before launch)

1. Confirm the app as built (diary, counts, charts, PDF, education page) is not a medical device, and that MHRA's mental-health "low functionality" test [C] reads across to a gynaecology diary. Should we ask MHRA for a written view?
2. The owner wants a PCOS score. Is there any form of it (for example, a plain Rotterdam checklist she fills in herself with no app-computed result) that stays outside the Regulations? If not, what is the realistic class, route, cost and time, and does selling through a UK-wide App Store listing also trigger Northern Ireland (EU MDR) rules?
3. Blood results: is showing her typed-in lab range next to her number safe? Is a self-ticked "lab flagged this" safe?
4. Personal exposure of the founders as directors or sole traders under CPA 1987 s12 and MMD Act 2021 ss28 to 30. Should the app sit in a limited company before launch?
5. Controller identity and the App Store seller being a coworker's account: who is legally the controller and the trader? Does Apple guideline 5.1.1(ix) require a legal entity?
6. Is deleting the account an adequate way to withdraw consent? Is a self-declared 16+ age gate enough for health data, and does admitting 16 and 17 year olds bring the Children's code fully into play? Should the age be 18?
7. US processors (Render, Resend): data bridge or UK Addendum, and is routing health records through a US server defensible when an EU or UK region exists?
8. Photos: sign-off on a model release template, and on any stock licence, for use in a PCOS and endometriosis context.
9. Terms: liability wording against CRA 2015 ss47 and 65, and whether a duty of confidence to users should be stated.
10. Subscriptions: what the DMCC regime (expected 1 January 2027) requires of an app that bills through Apple.
11. "For women" wording and any wish to restrict who may sign up.
12. Insurance needed at launch.

### 8.3 What I could not verify (summary)

Approved-body cost and time; EU MDR Rule 11 text; NICE Evidence Standards Framework; NHS App integration; DCB0129 detail; Natural Cycles and Ada device classes at source; Flo's UK exclusion of its Symptom Checker at source; Endo-App class and DiGA status at BfArM; any UK prosecution of an app maker; PECR fine levels; push-notification rules; statutory definition of "health record"; ASA "posed by model" position; passing off and image rights; UCTA; product liability for software; insurance; whether the draft subscription regulations have been made; DPF certification of Render, Resend and Supabase.

Status: COMPLETE (first full pass), 13 November 2026.

---

## 9. Second pass

Status: second pass complete (13 Nov 2026, evening). Same rules: sources opened this session, nothing from memory. Draft wording in 9.2 to 9.4 is mine, built on the green mechanisms in section 1; it is a proposal for the owner and a solicitor, not approved copy.

### 9.1 Closing the NOT VERIFIED list

| Item | Result | Source |
|---|---|---|
| Northern Ireland | **Verified.** "The requirements in the EU MDR have applied in Northern Ireland since 26 May 2021." "CE marking is required for the Northern Ireland market." A GB-based maker must appoint an EU or NI authorised representative. GB accepts CE-marked devices under EU MDR until 30 June 2030 on current dates (and the 21 Oct 2026 announcement says acceptance will continue long term). The page does not name the Windsor Framework | https://www.gov.uk/guidance/regulating-medical-devices-in-the-uk (updated 20 Feb 2026) |
| EU MDR Rule 11 text | **Still NOT VERIFIED.** EUR-Lex returned 404 to the fetch tool on three URLs and legislation.gov.uk shows the annex as dots. MHRA's own guidance [C p43] confirms that an app sold through a UK-wide store must meet both GB and NI rules, and that EU MDR classification differs. A solicitor or regulatory consultant must read Rule 11 | tried: eur-lex.europa.eu CELEX 32017R0745; legislation.gov.uk/eur/2017/745/annex/VIII |
| Flo Symptom Checker | **Verified.** US App Store listing: Premium feature "Symptom Checker that provides educational information on polyendocrine metabolic ovarian syndrome, endometriosis, and uterine fibroids", footnote "Not available in the UK, EU, Iceland, Liechtenstein, Norway, or Switzerland." Flo's clinician site: "This feature is not available in the UK or Europe." The UK listing does not mention it. Flo's regulatory reason is not stated anywhere I read; that it is withheld because of device rules is an inference | https://apps.apple.com/us/app/flo-cycle-period-tracker/id1038369065 ; https://med.flo.health/about ; https://apps.apple.com/gb/app/flo-cycle-period-tracker/id1038369065 |
| Natural Cycles class | **Not verified at source.** Maker's help page and NICE MIB244 both block the fetch tool (403). Search results quote both as "CE-marked class IIb" | search only |
| Ada class | **Not verified at source** (ada.com help page 404). Search results show Ada's own pages disagree with each other on the consumer app (Class I under the old directive; IIa under EU MDR), and say the enterprise product is UKCA marked and MHRA registered | search only |
| NICE Evidence Standards Framework tiers | **Not verified.** nice.org.uk returns 403 to the fetch tool on every page tried | — |
| Paid stock: Adobe Stock | **Verified (PDF read in full).** You may not "use the Stock Assets in a manner, or in connection with a subject, that a reasonable person could consider unflattering, immoral, offensive, obscene, or controversial ... examples of which could include ... implying mental or physical impairment". No disclaimer route is offered in that clause | https://www.adobe.com/go/stockterms_uk (Adobe Stock Product Specific Terms, clause (E)) |
| Paid stock: iStock (Getty group) | **Verified.** Section 3.5: content featuring models used for a subject "unflattering or unduly controversial to a reasonable person (for example, sexually transmitted diseases)" needs a statement that it is for illustrative purposes only and that any person is a model, "for example: 'Stock photo. Posed by model.'" Section 9.1: iStock warrants that "all necessary model and/or property releases" have been obtained for non-editorial content. The clause's example is STDs; it does not name gynaecological conditions | https://www.istockphoto.com/legal/license-agreement |
| Paid stock: Shutterstock | **Partly verified.** Contributor help: "A sensitive use license allows an image of a recognizable model to be used in a way that might cause a reasonable person to believe that the subject ... suffers from a physical or mental health condition" or "endorses ... a particular product". So sensitive use is a separate, higher licence. The customer licence page (403) and which tier includes it: NOT VERIFIED | https://submit.shutterstock.com/help/en/articles/10594576-what-is-a-sensitive-use-license |
| Paid stock: Getty Images | **Not verified** (403) | — |
| ASA on stock photos | **Verified, one ruling.** Prime Star Shop Ltd t/a Branshaws, 16 August 2023: complaint that stock photos showed the testimonials were fake was **not upheld**: "it was not unreasonable for advertisers to use stock imagery, providing that the testimony was genuine". No ASA ruling found about a stock photo implying a health condition | https://www.asa.org.uk/rulings/prime-star-shop-ltd-a22-1174121-prime-star-shop-ltd.html |
| ASA on before/after and disclaimers | **Verified.** Hold "signed and dated proof that the photos are genuine and have not been manipulated". Photos are implied efficacy claims even without labels. "If the advertisement is inherently misleading, it remains so regardless of any superimposed disclaimer or qualification." | https://www.asa.org.uk/advice-online/before-and-after-photos.html |

Does "posed by model" satisfy the clauses? iStock: yes, that is the remedy its licence names. Shutterstock: only with the sensitive-use licence tier, and a statement to the same effect (statement requirement seen in search results of the contributor terms, not opened). Adobe: no, the standard terms simply forbid implying impairment. Pexels: no, forbidden outright. Unsplash: gives no release at all.

### 9.2 The lawful substitute for the score

The owner's aim: she should feel the app tells her something about PCOS or endometriosis. The lawful way is to give her **the doctors' checklist to read** and **her own record to show**, and let her and her GP join the two. The app never joins them.

Three build rules that keep everything below green:
1. Education pages are **fixed content, identical for every user**, opened like a chapter [C task C; A p10 "patient medical education"]. No part of the page reads her data.
2. Her records are shown **without change, ranking or selection by condition** [C tasks A, B]. Counts must be checkable by tapping through [C Note 1].
3. The two never share a screen region, a colour, an icon, a tick or a number. No "based on your records". No deep link from a criterion to "your matching entries".

**Naming.** The NHS website now titles the condition "Polyendocrine metabolic ovarian syndrome (PMOS)" and says it "used to be called polycystic ovary syndrome (PCOS)" (reviewed 30 June 2026). https://www.nhs.uk/conditions/polycystic-ovary-syndrome-pcos/ . The 2023 guideline still says PCOS. Use "PMOS (previously called PCOS)" on first mention, then PMOS, and keep "PCOS" searchable.

#### (a) Education pages: "What doctors look for"

Sources for the medical content: NHS PMOS pages (above, and https://www.nhs.uk/conditions/polycystic-ovary-syndrome-pcos/diagnosis/); the MJA summary of the 2023 International Evidence-based Guideline, open access CC BY 4.0 (https://www.mja.com.au/journal/2024/221/7/summary-2023-international-evidence-based-guideline-assessment-and-management); NHS endometriosis page reviewed 27 August 2024 (https://www.nhs.uk/conditions/endometriosis/). NICE NG73 wording is from a search result only (nice.org.uk blocks the fetch tool): **check NG73 recommendation 1.2.1 at source before shipping.** Reuse terms for NHS website text: **NOT VERIFIED**; paraphrase and link rather than copy. A clinician should review both pages before release.

Draft screen, PMOS:

> **PMOS (previously called PCOS): what doctors look for**
> *General information. The same for everyone. It is not about you and the app has not looked at your records.*
>
> **Symptoms the NHS lists**
> Irregular periods or long gaps between periods. Excess hair growth, or hair loss. Weight gain or difficulty losing weight. Difficulty getting pregnant. Oily skin and acne. Persistent tiredness. Depression or anxiety. Thick, dark patches of skin on the neck or armpits.
> Symptoms can be mild or severe. Some people have none. These symptoms are common and have many causes.
>
> **How doctors decide (2023 international guideline, adults)**
> A doctor looks for at least two of these three:
> 1. Irregular cycles or signs that ovulation is not regular.
> 2. Signs of higher androgen hormones, either on the body (such as excess hair growth) or in a blood test.
> 3. Polycystic ovaries on an ultrasound scan, or a raised AMH blood test (one or the other, not both).
> For teenagers the rules differ: both of the first two are needed, and scans and AMH are not used.
>
> **Tests a GP may arrange (NHS)**
> Blood tests for hormone levels and insulin resistance. An ultrasound scan of the ovaries, only if you are over 18.
>
> Only a doctor can diagnose PMOS. If you think you might have it, or your symptoms affect your daily life, the NHS says to see a GP.
> Sources: NHS, reviewed June 2026. International PCOS guideline 2023. [links]

Draft screen, endometriosis:

> **Endometriosis: what doctors look for**
> *General information. The same for everyone. It is not about you and the app has not looked at your records.*
>
> **Symptoms the NHS lists**
> Severe period pain that stops you doing normal activities. Heavy periods. Pain in the lower tummy and back (pelvic area). Pain when peeing or pooing. Pain during or after sex. Extreme tiredness. Difficulty getting pregnant. Low mood or anxiety.
>
> **What makes a doctor suspect it (NICE guideline NG73)**
> NICE tells doctors to suspect endometriosis when someone has one or more of: long-lasting pelvic pain; period pain that affects daily activities and quality of life [plus the further items in NG73 1.2.1: confirm the full list at source]. Doctors are also told to ask whether a close relative has it.
>
> **How it is diagnosed (NHS)**
> A GP asks about symptoms and family history and may examine you. Tests can include an ultrasound scan, an MRI scan, or a laparoscopy (keyhole surgery with a camera). Diagnosis can take a long time because the symptoms look like other conditions.
>
> Only a doctor can diagnose endometriosis. If you think you might have it, or your symptoms affect your daily life, work or relationships, the NHS says to see a GP.
> Sources: NHS, reviewed August 2024. NICE NG73. [links]

"Your records" stays where it already lives (Evidence tab, the report). If the designers want it reachable from the education page, use one plain button at the very end, after the sources, worded **"Open my record"**, leading to the normal unfiltered record. Not "See how you compare". Not "Check my record". No preview of her data on the education page.

Why this is green and where it stops being green: [A1] "Software that offers only reference information about the conditions listed" is unlikely to be a device; [A2] educational tools "can provide examples" but "Providing the calculation is likely to qualify the tool as a device". The moment the app pre-selects which condition page to show her because of what she logged, or orders her record by a condition's criteria, it is outputting "a subset of those medical conditions that match the input symptoms" [A1]. So: both pages are in a fixed "Learn" list for everyone, in a fixed order.

#### (b) "Questions you could ask your GP"

Green because it is fixed content and referral advice: software that "offers only lifestyle treatment choices or referral advice (e.g. see your GP)" is unlikely to be a device [A p12]; so are "general recommendations to seek further advice" [A p20].

> **Questions you could ask your GP**
> *The same list for everyone. Pick the ones that fit you.*
> - "These are the symptoms I have recorded and the dates. What could be causing them?"
> - "Could this be endometriosis or PMOS (PCOS)? What would rule them in or out?"
> - "What tests are available, and can I have them?"
> - "Would a referral to a gynaecologist or a hormone specialist be appropriate?"
> - "If the tests come back normal and I still have symptoms, what is the next step?"
> - "Can this be written in my notes, including that I asked about it today?"
> - "When should I come back if things do not improve?"

She may tick questions to add to her report (her choice, stored without change). The app must not pre-tick or suggest questions from her data.

#### (c) "Record completeness" indicator

My reading: **green if it only counts what she has entered.** A count of entries per category is "stores data without change" plus "an easily verifiable calculation" [C tasks A and D; C Function 15], and it says nothing about a disease. MHRA's own caution still applies: "features that enhance the data presented may bring it into the remit" [A p21]. It stays low only on these conditions:

- It measures **the record**, never her. Categories are the app's own sections, the same for everyone.
- No target tied to a condition. Not "3 of 5 things needed for a PMOS diagnosis". Not "enough evidence".
- No percentage "strength", no colour grading, no "strong/weak record" verdict. A neutral count and a date range only.
- Every count taps through to the entries.
- This is my reading of [C], which is mental-health guidance. It is on the solicitor list (9.5).

Safe wording:

> **What is in your record**
> Pain: 18 days recorded (3 Oct to 12 Nov)
> Bleeding: 4 periods recorded
> Medicines: 2 listed
> Blood tests: none added yet
> Appointment notes: 1
> *This shows what you have entered. It says nothing about your health.*

Safe prompts: "Add a blood test result", "No bleeding recorded in October. Add one?" (a reminder about the record). Unsafe: "Your record is 70% ready for diagnosis", "Strong evidence", "You have enough to show your GP that...", "Missing: hormone test needed for PMOS".

#### (d) Lab results display

> **Add a blood test result**
> Test name (as written on your report): [ Testosterone ]
> Your result: [ 2.9 ] Unit: [ nmol/L ]
> Range printed on your report: [ 0.3 ] to [ 1.9 ]
> Date of test: [ 4 Nov 2026 ] Lab or clinic (optional): [ ]
> [ ] My lab marked this as outside its range
> *Copy these from your report. Zeeba does not check results or ranges and cannot tell you what they mean. Ask the clinician who ordered the test.*

Shown back as plain text, one style for every row: "Testosterone 2.9 nmol/L. Range on report: 0.3 to 1.9. Marked outside range by lab: yes (you ticked this). 4 Nov 2026."

Rules: free-text test name or a neutral picker with no built-in ranges; the app never fills in a range; no red or amber, no arrows, no sorting "abnormal first"; no comparison computed by the app even though it could ([C] Function 16: an automatic flag on a diary graph is "High"). Charting her values over time against the range she typed is the amber edge: leave it out of v1 or ask the solicitor. Because lab results are IVD data, [A p15] is the page a regulator would cite: software "that gives information about a condition or disease from results generated by an IVD ... entered manually by the user" may be a device when it is intended to diagnose or "calculate clinical risk".

#### (e) Footer, store sentences, and phrases never to use

One-line footer (app screens and every PDF page):
> Zeeba Health keeps your own record. It does not diagnose, and it is not medical advice. Talk to a doctor before making medical decisions.

Extra PDF line: "Recorded by the patient in Zeeba Health between [dates]. Not a clinical record. Not checked by a clinician."

Store-listing sentences that stay inside the line:
- "Record your symptoms, pain, bleeding, medicines and test results in one place."
- "See your own entries as clear charts and dated counts."
- "Make a PDF summary to take to your appointment."
- "Read what the NHS and clinical guidelines say doctors look for in PMOS (PCOS) and endometriosis."
- "Prepare questions for your GP."
- "Your record stays yours: export it or delete it at any time."
- Google Play requires this in the description: "Zeeba Health is not a medical device and does not diagnose, treat, cure, or prevent any medical condition. Consult a healthcare professional for medical advice, diagnosis, or treatment." (https://support.google.com/googleplay/android-developer/answer/16679511). Note MHRA says such a line does not protect an app that makes medical claims elsewhere [A p11], so it is an addition, not a shield.

Ten phrases never to use (app, store, website, social, testimonials):
1. "Find out if you have PCOS / endometriosis"
2. "Your PCOS score" / "risk score" / "likelihood"
3. "Your symptoms match…" / "You meet 2 of 3 criteria"
4. "Symptom checker" / "self-assessment" / "triage"
5. "Detects" / "spots" / "screens for" / "predicts"
6. "Get diagnosed faster" / "helped me get diagnosed" (as a claim)
7. "Clinically proven" / "medically validated" / "doctor approved" / "NHS approved"
8. "Abnormal" / "high" / "low" / "worsening" said by the app about her data
9. "Proof you have…" / "evidence of endometriosis" (say "a record of your symptoms")
10. "Treats" / "manages your condition" / "reduces pain" / "controls your hormones"
Sources: MHRA indicative words [A p11, p20, p22, A1, A2]; CAP 12.1, 12.2.

Note on the brand line. "Evidence" and "proof" are safe when they mean her dated record of symptoms. They cross the line when the object is a condition ("proof of endometriosis").

### 9.3 Consent and privacy copy

Built on the ICO pages in section 2.1: a clear statement she actively agrees to; names the kinds of special category data; names the controller; says how to withdraw; separate from the terms; versioned record. Changing the wording means bumping `CONSENT_VERSION` (project rule).

Draft consent screen:

> **Your health information**
> To keep your record, Zeeba Health needs to store health information that you choose to enter:
> - symptoms, pain levels and where on the body
> - periods and bleeding
> - medicines
> - blood test and hormone results
> - appointment notes and notes for your doctor
>
> [Controller legal name] is responsible for it. We use it only to show you your record and make your summary. We do not sell it, use it for advertising, or use it for research. It is stored in [the EU (Ireland)] and passes through our server in [the United States] under the safeguards UK law requires. [Read the privacy policy]
>
> You can withdraw this consent at any time in Profile → Delete account. That deletes your record. You can download a copy first. The app cannot keep a record for you without this consent.
>
> [ ] **I agree to Zeeba Health storing the health information I enter, as described above.**
> [ ] I confirm I am 18 or over.
>
> [ Agree and continue ] (disabled until both are ticked) [ Not now ]

Notes: two separate unticked boxes; the consent sentence is the "clear statement". Store user id, timestamp, wording version, and both tick values. Do not bundle with Terms acceptance. If chat or analytics are ever switched on, each needs its own separate line, not this one. Re-ask when the wording version changes, and review at two years (ICO default suggestion). The bracketed storage sentence must match the real hosting and signed agreements on the day.

**16+ or 18+? Recommendation: 18+ for launch.** Reasons, each from a source read:
- The Children's code covers anyone under 18 likely to use the service, even if not aimed at them (ICO). At 16+ the code applies in full and the DPIA must assess it. At 18+ with a declared-age gate the exposure is smaller, though the code can still apply if under-18s are in fact likely to use it.
- The 2025 Act makes children's needs "explicitly required" for services likely to be used by children.
- The medicine differs under 18: the 2023 guideline uses different criteria for adolescents, and the NHS says the ovary ultrasound is "only done if you are over 18". One education page cannot serve both groups honestly.
- Ministers can now raise the digital consent age up to 16 by regulations (UK GDPR Art 8(2A), April 2026), so the rules for under-18s are moving.
- Apple 5.1.4 requires compliance with all children's privacy laws where data is collected from a minor.
The cost: NICE NG73 explicitly includes "young women aged 17 and under", so 16 and 17 year olds are a real group in need. Suggested path: launch 18+, then open to 16+ later with a Children's code assessment, adolescent-specific education text and a solicitor's sign-off. A self-declared tick is the only age check either way; whether that is enough is on the solicitor list. The privacy page and DPIA currently say 16: change both if the owner accepts 18.

Complaints line (duty under the Data (Use and Access) Act 2025: a way to complain, acknowledgement within 30 days, response without undue delay; ICO summary page in 2.1). For the privacy page and Profile → Help:

> **How to complain to us**
> If you are unhappy with how we have used your information, tell us at [privacy@…] or with the form in Profile → Help → Make a complaint. We will confirm we have received it within 30 days, look into it, and tell you the outcome without undue delay. If you are still unhappy, you can complain to the Information Commissioner's Office at ico.org.uk/make-a-complaint.

Also add to the privacy page "What we store": "blood test and hormone results you type in". Keep a simple complaints log (date received, date acknowledged, outcome). The exact statutory wording of the complaints duty was read from the ICO summary, not the Act: solicitor to confirm.

### 9.4 Photographs: recommendation for the shipped app

**Recommendation: option 1, faceless photography (or illustration and Wren), for everything inside the app and on the store listing. Use option 2, a commissioned shoot with releases, only where the owner truly wants faces (website hero, press, ads). Avoid option 3 for anything near condition names.**

| Option | Verdict | The clauses that decide it |
|---|---|---|
| 1. Faceless: hands, backs, cropped figures, objects (hot water bottle, diary, pill strip, waiting room), texture, illustration, Wren | **Use.** No identifiable person, so nothing on screen says a real woman has a condition or endorses the app | Pexels and Unsplash limits are about "identifiable" or "recognizable" people. Check each image is truly unrecognisable (no face, tattoo, distinctive scar or jewellery); one strict library treats a turned-away face as still identifiable (Austockphoto, search result only). Free-stock copyright licence still applies: Unsplash and Pexels are fine for this |
| 2. Commissioned shoot with signed releases | **Use where faces matter.** The only route where the woman herself has agreed to appear in an app about PMOS and endometriosis | Release should name: Zeeba Health, app + store + website + ads, that the context is women's health conditions including endometriosis and PMOS, that she is a model and no statement about her own health is made (or, if she is a real user, her specific written consent), duration, and how she can ask for removal. Photographer assigns or licenses copyright in writing. Keep both documents. Release template: solicitor |
| 3. Licensed stock with model release and sensitive-use permission | **Avoid in the app. Possible on the website with care.** | Adobe Stock: forbidden to use in connection with a subject "implying mental or physical impairment": no caption cures it. Pexels: may not portray a recognisable person "as suffering from ... a physical or mental ailment". Unsplash: no releases at all. iStock: allowed with "Stock photo. Posed by model." and a release warranty (s3.5, s9.1). Shutterstock: needs the separate sensitive-use licence. Getty: not read. And every onboarding screen, store screenshot and ad would need the caption |

Why not "stock plus caption" in the app even where the licence allows it: a "posed by model" line on warm, personal screens works against the trust the product is built on; the ASA says a disclaimer does not rescue something "inherently misleading"; and a stock face beside a quote becomes a testimonial, which must be genuine with proof and permission (CAP 3.47, 3.50; the Branshaws ruling accepts stock imagery only because "the testimony was genuine"). If a stock face is ever used with a real user's quote, say so: "Real user quote. Photo posed by model."

Never, under any option: a face next to a name, a quote she did not give, a condition label, a "before/after", or "women like you".

### 9.5 Additions to the solicitor list

13. Does the fixed education page plus a separate, unfiltered record stay outside the Regulations, and does a single "Open my record" button at the end of the page change that?
14. Is a neutral "what is in your record" count safe, and is charting her lab values against the range she typed safe?
15. May NHS website text and NICE recommendations be reproduced, or must they be paraphrased and linked? (Reuse terms not read.)
16. Read EU MDR Annex VIII Rule 11 for the Northern Ireland position, since the App Store sells UK-wide.
17. 18+ versus 16+, and whether a self-declared tick is an adequate age check.

### 9.6 Still not verified after the second pass

EU MDR Rule 11 text; Natural Cycles and Ada classes at source; NICE Evidence Standards Framework; NICE NG73 wording at source; Getty and Shutterstock customer licence text; NHS content reuse terms; the statutory text of the complaints duty; plus everything else still listed in 8.3. The fetch tool was blocked by nice.org.uk, eur-lex.europa.eu, gettyimages, shutterstock.com/license, naturalcycles help and ada.com.
