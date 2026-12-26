@IsTest
private class AccountHealthActionTest {

    private static Account makeAccount(String name, String rating, String notes) {
        Account a = new Account(Name = name, Rating = rating, Description = notes);
        insert a;
        return a;
    }

    private static Opportunity makeOpp(Id accountId, String stage) {
        return new Opportunity(Name = stage, AccountId = accountId, StageName = stage,
            Amount = 1000, CloseDate = Date.today().addDays(10));
    }

    private static AccountHealthAction.Result check(Id accountId) {
        AccountHealthAction.Request r = new AccountHealthAction.Request();
        r.accountId = accountId;
        return AccountHealthAction.getHealth(new List<AccountHealthAction.Request>{ r })[0];
    }

    @IsTest
    static void escalatedAccountIsAtRiskEvenWhenHot() {
        Account a = makeAccount('Test Escalated Co', 'Hot', 'Open support escalation');
        insert makeOpp(a.Id, 'Prospecting');

        AccountHealthAction.Result res = check(a.Id);

        // 50 + 15 (Hot) + 15 (pipeline) - 45 (escalation)
        Assert.areEqual(35, res.score);
        Assert.areEqual('At Risk', res.status);
        Assert.isTrue(res.reasons.contains('Escalation'));
    }

    @IsTest
    static void warmAccountWithPipelineIsHealthy() {
        Account a = makeAccount('Test Warm Co', 'Warm', null);
        insert makeOpp(a.Id, 'Prospecting');

        AccountHealthAction.Result res = check(a.Id);

        // 50 + 5 (Warm) + 15 (pipeline)
        Assert.areEqual(70, res.score);
        Assert.areEqual('Healthy', res.status);
    }

    @IsTest
    static void hotAccountWithOnlyWonDealIsWatch() {
        Account a = makeAccount('Test Won Co', 'Hot', null);
        insert makeOpp(a.Id, 'Closed Won');

        AccountHealthAction.Result res = check(a.Id);

        // 50 + 15 (Hot) - 10 (no pipeline) + 10 (won)
        Assert.areEqual(65, res.score);
        Assert.areEqual('Watch', res.status);
    }

    @IsTest
    static void coldAccountWithLossIsAtRisk() {
        Account a = makeAccount('Test Cold Co', 'Cold', null);
        insert makeOpp(a.Id, 'Closed Lost');

        // 50 - 15 (Cold) - 10 (no pipeline) - 10 (lost)
        Assert.areEqual(15, check(a.Id).score);
    }

    @IsTest
    static void missingAccountReturnsNotFound() {
        Account a = makeAccount('Test Gone Co', null, null);
        Id goneId = a.Id;
        delete a;

        AccountHealthAction.Result res = check(goneId);

        Assert.areEqual('Not Found', res.status);
        Assert.isNull(res.score);
    }

    @IsTest
    static void boardReturnsSameScoreAsAgentAction() {
        Account a = makeAccount('Test Board Co', 'Warm', null);

        List<AccountHealthController.Row> rows = AccountHealthController.getBoard();

        Assert.areEqual(1, rows.size());
        Assert.areEqual('Test Board Co', rows[0].name);
        Assert.areEqual(check(a.Id).score, rows[0].score);
    }

    @IsTest
    static void followUpCreatesHighPriorityTask() {
        Account a = makeAccount('Test Task Co', null, null);

        String message = AccountHealthController.createFollowUp(a.Id, 'Call the customer');

        Task t = [SELECT Subject, Priority, OwnerId, ActivityDate FROM Task WHERE WhatId = :a.Id];
        Assert.areEqual('Call the customer', t.Subject);
        Assert.areEqual('High', t.Priority);
        Assert.areEqual(UserInfo.getUserId(), t.OwnerId);
        Assert.areEqual(Date.today().addDays(2), t.ActivityDate);
        Assert.isTrue(message.contains('created'));
    }
}