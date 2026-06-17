public without sharing class AI_TaskQueueable implements Queueable, Database.AllowsCallouts {
    
    private List<Id> contactIds;
    
    public AI_TaskQueueable(List<Id> ids) {
        this.contactIds = ids;
    }
    
    public void execute(QueueableContext context) {
        // Now we are in a clean Async Apex context
        if(contactIds != null && !contactIds.isEmpty()) {
            AI_TaskTriggerHandler.run(contactIds);
        }
    }
}