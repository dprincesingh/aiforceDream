/**
 * Renewal Rescue demo: thin controller for the accountHealthBoard LWC.
 * It holds no rules of its own; it reuses the same actions the agent calls.
 */
public with sharing class AccountHealthController {

    private static final Integer MAX_ACCOUNTS = 50;

    public class Row {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public Integer score;
        @AuraEnabled public String status;
        @AuraEnabled public String reasons;
    }

    @AuraEnabled
    public static List<Row> getBoard() {
        List<AccountHealthAction.Request> requests = new List<AccountHealthAction.Request>();
        for (Account a : [SELECT Id FROM Account WITH USER_MODE ORDER BY LastModifiedDate DESC LIMIT :MAX_ACCOUNTS]) {
            AccountHealthAction.Request r = new AccountHealthAction.Request();
            r.accountId = a.Id;
            requests.add(r);
        }

        List<AccountHealthAction.Result> results = AccountHealthAction.getHealth(requests);
        List<Row> rows = new List<Row>();
        for (Integer i = 0; i < results.size(); i++) {
            Row row = new Row();
            row.id = requests[i].accountId;
            row.name = results[i].accountName;
            row.score = results[i].score;
            row.status = results[i].status;
            row.reasons = results[i].reasons;
            rows.add(row);
        }
        return rows;
    }

    @AuraEnabled
    public static String createFollowUp(Id accountId, String subject) {
        AccountFollowUpAction.Request r = new AccountFollowUpAction.Request();
        r.accountId = accountId;
        r.subject = subject;
        try {
            return AccountFollowUpAction.createFollowUps(
                new List<AccountFollowUpAction.Request>{ r })[0].message;
        } catch (DmlException e) {
            throw new AuraHandledException(e.getDmlMessage(0));
        }
    }
}