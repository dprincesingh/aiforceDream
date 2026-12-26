/**
 * Renewal Rescue demo: creates a high-priority follow-up Task on an Account.
 * Used by BOTH the agent (invocable action) and the LWC screen.
 */
public with sharing class AccountFollowUpAction {

    private static final Integer DEFAULT_DUE_DAYS = 2;

    public class Request {
        @InvocableVariable(label='Account ID' description='The Salesforce ID of the Account to follow up on.' required=true)
        public Id accountId;
        @InvocableVariable(label='Subject' description='Short subject line for the follow-up task.' required=true)
        public String subject;
    }

    public class Result {
        @InvocableVariable(label='Task ID' description='The Salesforce ID of the created Task.')
        public Id taskId;
        @InvocableVariable(label='Message' description='Confirmation that the task was created, with its due date.')
        public String message;
    }

    @InvocableMethod(
        label='Create Account Follow-Up'
        description='Creates a high-priority follow-up Task on an Account, assigned to the current user and due in 2 days. Use only when the user asks to create a follow-up, task or reminder for an account.'
        category='AIForce')
    public static List<Result> createFollowUps(List<Request> requests) {
        List<Task> tasks = new List<Task>();
        for (Request r : requests) {
            tasks.add(new Task(
                WhatId = r.accountId,
                OwnerId = UserInfo.getUserId(),
                Subject = r.subject.left(255),
                Priority = 'High',
                Status = 'Not Started',
                ActivityDate = Date.today().addDays(DEFAULT_DUE_DAYS)
            ));
        }
        insert as user tasks;

        List<Result> results = new List<Result>();
        for (Task t : tasks) {
            Result res = new Result();
            res.taskId = t.Id;
            res.message = 'Follow-up task created, due ' + t.ActivityDate.format() + '.';
            results.add(res);
        }
        return results;
    }
}