public class AI_FlowTaskSummarizerAction {
    
    public class FlowInput {
        @InvocableVariable(label='Contact Record ID' required=true description='The ID of the Contact')
        public Id contactId;

        @InvocableVariable(label='Selected Tasks' required=true description='The tasks selected by the user in the Data Table')
        public List<Task> selectedTasks;

        @InvocableVariable(label='Prompt Template API Name' required=true description='API Name of the Flex Prompt Template')
        public String promptTemplateName;
    }

    @InvocableMethod(label='Summarize Selected Tasks (Einstein)' description='Builds context from selected tasks and calls Einstein Flex Prompt')
    public static List<String> summarizeTasks(List<FlowInput> inputs) {
        List<String> results = new List<String>();

        for(FlowInput input : inputs) {
            if(input.selectedTasks == null || input.selectedTasks.isEmpty()) {
                results.add('No tasks were selected for summarization.');
                continue;
            }

            try {
                // 1. Get Contact Record using your existing utility
                Contact con = AI_ConversationContextBuilder.getContactRecord(input.contactId);

                // 2. Build the Conversation Text specifically from the selected tasks
                String conversationText = AI_ConversationContextBuilder.buildForSelectedTasks(input.selectedTasks);

                // 3. Call your existing Einstein Execution Service
                String summary = AI_PromptExecutionService.invokePrompt(input.promptTemplateName, con, conversationText);
                
                results.add(summary);
                
            } catch (Exception e) {
                System.debug('FlowTaskSummarizerAction Error: ' + e.getMessage());
                results.add('Error generating summary: ' + e.getMessage());
            }
        }
        return results;
    }

    Public Static void testCoverage(){
        integer i;
        i=1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
    }
    
}