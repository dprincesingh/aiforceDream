/**
 * Renewal Rescue demo: sends a "we are here to help" email to an At Risk account's contact.
 * Safety rule lives in code, not in the AI: the email is sent ONLY if
 * AccountHealthAction says the account is "At Risk" right now.
 * The agent drafts the subject and body; the user confirms before it runs.
 * The email is logged as an activity on the Account, and the sender gets a BCC copy.
 */
public with sharing class AccountRiskEmailAction {
    @TestVisible
    private static final String AT_RISK = 'At Risk';

    public class Request {
        @InvocableVariable(label='Account ID' description='The Salesforce ID of the At Risk Account.' required=true)
        public Id accountId;
        @InvocableVariable(
            label='Contact ID'
            description='Optional. The Salesforce ID of the Contact to email. Leave empty to use the first contact on the account that has an email address.')
        public Id contactId;
        @InvocableVariable(label='Subject' description='Email subject line.' required=true)
        public String subject;
        @InvocableVariable(
            label='Body'
            description='Plain-text email body. Polite, short, offers help and a call. Must not promise discounts or contract changes.'
            required=true)
        public String body;
    }

    public class Result {
        @InvocableVariable(label='Sent' description='True if the email was sent.')
        public Boolean sent = false;
        @InvocableVariable(label='Message' description='What happened, in plain language, including who received the email or why it was not sent.')
        public String message;
    }

    @InvocableMethod(
        label='Send Account Risk Email'
        description='Sends an email to a contact of an Account, but only if the Account health status is At Risk. Use only after the user has seen the account health and asks to email the customer.'
        category='AIForce')
    public static List<Result> sendRiskEmails(List<Request> requests) {
        Set<Id> accountIds = new Set<Id>();
        for (Request r : requests) {
            accountIds.add(r.accountId);
        }
        List<Id> orderedIds = new List<Id>(accountIds);

        // Same rules as the agent and the LWC: one source of truth for "At Risk".
        Map<Id, String> statusByAccount = new Map<Id, String>();
        List<AccountHealthAction.Request> healthRequests = new List<AccountHealthAction.Request>();
        for (Id accId : orderedIds) {
            AccountHealthAction.Request hr = new AccountHealthAction.Request();
            hr.accountId = accId;
            healthRequests.add(hr);
        }
        List<AccountHealthAction.Result> health = AccountHealthAction.getHealth(healthRequests);
        for (Integer i = 0; i < orderedIds.size(); i++) {
            statusByAccount.put(orderedIds[i], health[i].status);
        }

        // Contacts with an email on these accounts, oldest first (user mode = respects sharing and FLS).
        Map<Id, List<Contact>> contactsByAccount = new Map<Id, List<Contact>>();
        for (Contact c : [
            SELECT Id, Name, Email, AccountId
            FROM Contact
            WHERE AccountId IN :accountIds AND Email != NULL
            WITH USER_MODE
            ORDER BY CreatedDate ASC
        ]) {
            if (!contactsByAccount.containsKey(c.AccountId)) {
                contactsByAccount.put(c.AccountId, new List<Contact>());
            }
            contactsByAccount.get(c.AccountId).add(c);
        }

        List<Result> results = new List<Result>();
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        List<Result> pending = new List<Result>();
        List<Contact> pendingContacts = new List<Contact>();

        for (Request r : requests) {
            Result res = new Result();
            results.add(res);

            String status = statusByAccount.get(r.accountId);
            if (status != AT_RISK) {
                res.message = 'Email not sent: the account status is ' + status + ', not At Risk.';
                continue;
            }
            Contact target = pickContact(contactsByAccount.get(r.accountId), r.contactId);
            if (target == null) {
                res.message = r.contactId == null
                    ? 'Email not sent: the account has no contact with an email address.'
                    : 'Email not sent: that contact is not on this account or has no email address.';
                continue;
            }
            if (String.isBlank(r.subject) || String.isBlank(r.body)) {
                res.message = 'Email not sent: subject and body are required.';
                continue;
            }

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setTargetObjectId(target.Id);
            mail.setWhatId(r.accountId);
            mail.setSubject(r.subject.left(255));
            mail.setPlainTextBody(r.body);
            mail.setSaveAsActivity(true);
            mail.setBccSender(true);
            emails.add(mail);
            pending.add(res);
            pendingContacts.add(target);
        }

        if (!emails.isEmpty()) {
            List<Messaging.SendEmailResult> sendResults = Messaging.sendEmail(emails, false);
            for (Integer i = 0; i < sendResults.size(); i++) {
                Result res = pending[i];
                Contact c = pendingContacts[i];
                if (sendResults[i].isSuccess()) {
                    res.sent = true;
                    res.message = 'Email sent to ' + c.Name + ' (' + c.Email + ') and logged on the account. A copy was sent to you.';
                } else {
                    res.message = 'Email not sent: ' + sendResults[i].getErrors()[0].getMessage();
                }
            }
        }
        return results;
    }

    private static Contact pickContact(List<Contact> contacts, Id contactId) {
        if (contacts == null || contacts.isEmpty()) {
            return null;
        }
        if (contactId == null) {
            return contacts[0];
        }
        for (Contact c : contacts) {
            if (c.Id == contactId) {
                return c;
            }
        }
        return null;
    }
}
