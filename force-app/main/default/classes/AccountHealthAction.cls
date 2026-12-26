/**
 * Renewal Rescue demo: rule-based Account health score.
 * One set of rules, used by BOTH the agent (invocable action) and the LWC screen.
 * Deterministic on purpose: the same account data always gets the same score.
 * Runs "with sharing" + USER_MODE, so callers only see what the user can see.
 */
public with sharing class AccountHealthAction {

    public class Request {
        @InvocableVariable(label='Account ID' description='The Salesforce ID of the Account to check.' required=true)
        public Id accountId;
    }

    public class Result {
        @InvocableVariable(label='Account Name' description='Name of the Account that was checked.')
        public String accountName;
        @InvocableVariable(label='Health Score' description='Score from 0 to 100. Higher is healthier.')
        public Integer score;
        @InvocableVariable(label='Health Status' description='Healthy, Watch, At Risk, or Not Found.')
        public String status;
        @InvocableVariable(label='Reasons' description='Plain-language reasons behind the score.')
        public String reasons;
    }

    @InvocableMethod(
        label='Get Account Health'
        description='Calculates a rule-based health score (0-100) for an Account from its rating, open pipeline, won/lost deals and risk notes. Use when the user asks how an account is doing, its health, or whether it is at risk.'
        category='AIForce')
    public static List<Result> getHealth(List<Request> requests) {
        Set<Id> ids = new Set<Id>();
        for (Request r : requests) {
            ids.add(r.accountId);
        }
        Map<Id, Account> accounts = new Map<Id, Account>([
            SELECT Id, Name, Rating, Description,
                (SELECT Amount, IsClosed, IsWon FROM Opportunities)
            FROM Account
            WHERE Id IN :ids
            WITH USER_MODE
        ]);
        List<Result> results = new List<Result>();
        for (Request r : requests) {
            results.add(score(accounts.get(r.accountId)));
        }
        return results;
    }

    private static Result score(Account a) {
        Result res = new Result();
        if (a == null) {
            res.status = 'Not Found';
            res.reasons = 'Account not found, or you do not have access to it.';
            return res;
        }

        Integer s = 50;
        List<String> why = new List<String>();

        if (a.Rating == 'Hot') {
            s += 15;
            why.add('Rating is Hot (+15)');
        } else if (a.Rating == 'Warm') {
            s += 5;
            why.add('Rating is Warm (+5)');
        } else if (a.Rating == 'Cold') {
            s -= 15;
            why.add('Rating is Cold (-15)');
        }

        Decimal openPipeline = 0;
        Integer won = 0;
        Integer lost = 0;
        for (Opportunity o : a.Opportunities) {
            if (!o.IsClosed) {
                openPipeline += (o.Amount == null ? 0 : o.Amount);
            } else if (o.IsWon) {
                won++;
            } else {
                lost++;
            }
        }
        if (openPipeline > 0) {
            s += 15;
            why.add('Open pipeline of ' + openPipeline.format() + ' (+15)');
        } else {
            s -= 10;
            why.add('No open pipeline (-10)');
        }
        if (won > 0) {
            s += 10;
            why.add(won + ' closed-won deal(s) (+10)');
        }
        if (lost > 0) {
            s -= 10;
            why.add(lost + ' closed-lost deal(s) (-10)');
        }

        String notes = a.Description == null ? '' : a.Description.toLowerCase();
        if (notes.contains('escalation') || notes.contains('at risk')) {
            s -= 45;
            why.add('Escalation or risk noted on the account (-45)');
        }

        s = Math.max(0, Math.min(100, s));
        res.accountName = a.Name;
        res.score = s;
        res.status = s >= 70 ? 'Healthy' : (s >= 40 ? 'Watch' : 'At Risk');
        res.reasons = String.join(why, '; ');
        return res;
    }
}