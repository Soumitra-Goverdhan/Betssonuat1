public class AI_TaskAgentAction {

    @InvocableMethod(
        label='Process Task Conversations (Agent)'
        description='Generate either SUMMARY or EMAIL from task conversations'
    )
    public static List<String> run(List<Input> inputs) {

        if (inputs == null || inputs.isEmpty()) {
            return new List<String>{ 'No input provided.' };
        }

        Input req = inputs[0];

        if (req.contactId == null || String.isBlank(req.mode)) {
            return new List<String>{ 'ContactId and mode are required.' };
        }

        AI_TaskOrchestrator.Action action;
        try {
            action = AI_TaskOrchestrator.Action.valueOf(
                req.mode.trim().toUpperCase()
            );
        } catch (Exception e) {
            return new List<String>{
                'Invalid mode. Allowed values: SUMMARY or EMAIL.'
            };
        }

        //Execute SINGLE action only
        AI_TaskOrchestrator.Result result =
            AI_TaskOrchestrator.execute(
                req.contactId,
                new Set<AI_TaskOrchestrator.Action>{ action },
                AI_TaskOrchestrator.Mode.AGENT
            );

        //Return ONLY requested output
        if (action == AI_TaskOrchestrator.Action.SUMMARY) {
            return new List<String>{
                String.isNotBlank(result.summary)
                    ? result.summary
                    : 'No summary generated.'
            };
        }

        if (action == AI_TaskOrchestrator.Action.EMAIL) {
            return new List<String>{
                String.isNotBlank(result.email)
                    ? result.email
                    : 'No email generated.'
            };
        }

        return new List<String>{ 'No output generated.' };
    }

    public class Input {

        @InvocableVariable(
            label='Execution Mode'
            description='SUMMARY or EMAIL'
            required=true
        )
        public String mode;

        @InvocableVariable(
            label='Contact Id'
            description='Contact Id'
            required=true
        )
        public Id contactId;
    }
}