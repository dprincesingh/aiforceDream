@IsTest
private class AccountRiskEmailActionTest {
    @TestSetup
    static void setup() {
        // Cold (-15), no pipeline (-10), escalation note (-45) => score 0 => At Risk
        Account risky = new Account(Name = 'Risky Co', Rating = 'Cold', Description = 'Open escalation from CFO');
        // Hot (+15), no pipeline (-10) => 55 => Watch
        Account fine = new Account(Name = 'Fine Co', Rating = 'Hot');
        Account noContact = new Account(Name = 'Lonely Co', Rating = 'Cold', Description = 'at risk');
        insert new List<Account>{ risky, fine, noContact };
        insert new List<Contact>{
            new Contact(LastName = 'Risky', AccountId = risky.Id, Email = 'risky@test.example'),
            new Contact(LastName = 'Fine', AccountId = fine.Id, Email = 'fine@test.example')
        };
    }

    private static AccountRiskEmailAction.Request req(String accountName) {
        AccountRiskEmailAction.Request r = new AccountRiskEmailAction.Request();
        r.accountId = [SELECT Id FROM Account WHERE Name = :accountName].Id;
        r.subject = 'We want to help';
        r.body = 'Hello, can we schedule a call this week?';
        return r;
    }

    @IsTest
    static void sendsEmailWhenAtRisk() {
        Test.startTest();
        List<AccountRiskEmailAction.Result> res = AccountRiskEmailAction.sendRiskEmails(
            new List<AccountRiskEmailAction.Request>{ req('Risky Co') }
        );
        Integer emailCalls = Limits.getEmailInvocations();
        Test.stopTest();

        Assert.isTrue(res[0].sent, res[0].message);
        Assert.isTrue(res[0].message.contains('risky@test.example'), res[0].message);
        Assert.areEqual(1, emailCalls, 'One sendEmail call expected');
    }

    @IsTest
    static void doesNotSendWhenNotAtRisk() {
        Test.startTest();
        List<AccountRiskEmailAction.Result> res = AccountRiskEmailAction.sendRiskEmails(
            new List<AccountRiskEmailAction.Request>{ req('Fine Co') }
        );
        Integer emailCalls = Limits.getEmailInvocations();
        Test.stopTest();

        Assert.isFalse(res[0].sent);
        Assert.isTrue(res[0].message.contains('not At Risk'), res[0].message);
        Assert.areEqual(0, emailCalls, 'No email should be sent');
    }

    @IsTest
    static void doesNotSendWithoutContact() {
        List<AccountRiskEmailAction.Result> res = AccountRiskEmailAction.sendRiskEmails(
            new List<AccountRiskEmailAction.Request>{ req('Lonely Co') }
        );
        Assert.isFalse(res[0].sent);
        Assert.isTrue(res[0].message.contains('no contact'), res[0].message);
    }

    @IsTest
    static void rejectsContactFromAnotherAccount() {
        AccountRiskEmailAction.Request r = req('Risky Co');
        r.contactId = [SELECT Id FROM Contact WHERE LastName = 'Fine'].Id;
        List<AccountRiskEmailAction.Result> res = AccountRiskEmailAction.sendRiskEmails(
            new List<AccountRiskEmailAction.Request>{ r }
        );
        Assert.isFalse(res[0].sent);
        Assert.isTrue(res[0].message.contains('not on this account'), res[0].message);
    }

    @IsTest
    static void requiresSubjectAndBody() {
        AccountRiskEmailAction.Request r = req('Risky Co');
        r.body = ' ';
        List<AccountRiskEmailAction.Result> res = AccountRiskEmailAction.sendRiskEmails(
            new List<AccountRiskEmailAction.Request>{ r }
        );
        Assert.isFalse(res[0].sent);
        Assert.isTrue(res[0].message.contains('required'), res[0].message);
    }
}
