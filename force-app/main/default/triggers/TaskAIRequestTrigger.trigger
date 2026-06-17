trigger TaskAIRequestTrigger on Task_AI_Request__e (after insert) {
    List<Id> contactIds = new List<Id>();

    for (Task_AI_Request__e evt : Trigger.New) {
        if (evt.Contact_Id__c != null) {
            contactIds.add((Id) evt.Contact_Id__c);
        }
    }

    if (!contactIds.isEmpty()) {
        // Hand off to Queueable to escape the Platform Event Context
        //AI_TaskTriggerHandler.run(contactIds);
        System.enqueueJob(new AI_TaskQueueable(contactIds));
    }
}