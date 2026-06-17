public without sharing class AI_TaskTriggerHandler {
    @InvocableMethod(
        label='Process Task Conversations (Automation)'
        description='Runs SUMMARY, EMAIL, ACCOUNT updates from Task trigger'
    )
    public static void run(List<Id> contactIds) {
        
        if (contactIds == null || contactIds.isEmpty()) return;
        
        // Deduplicate just in case
        Set<Id> uniqueContactIds = new Set<Id>(contactIds);
        
        for (Id contactId : uniqueContactIds) {
            AI_TaskOrchestrator.execute(
                contactId,
                new Set<AI_TaskOrchestrator.Action>{
                    AI_TaskOrchestrator.Action.SUMMARY,
                        AI_TaskOrchestrator.Action.EMAIL,
                        AI_TaskOrchestrator.Action.ACCOUNT
                        },
                AI_TaskOrchestrator.Mode.AUTOMATION
            );
        }
    }
}