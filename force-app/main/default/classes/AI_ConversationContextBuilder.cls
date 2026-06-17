public class AI_ConversationContextBuilder {
    
    public class Request {
        @InvocableVariable(required=true)
        public Contact RelatedEntity;
    }
    
    public class Response {
        @InvocableVariable
        public String Prompt;
    }
    
    @InvocableMethod(
        label='Conversation String'
        description='Method to pass Conversation String to prompt template'
        CapabilityType='PromptTemplateType://einstein_gpt__fieldCompletion'
    )
    public static List<Response> getTasksPrompt(List<Request> requests) {
        if (requests == null || requests.size() != 1) {
            throw new IllegalArgumentException('The requests list must contain exactly one entry.');
        }
        
        String responseData = buildForContact(requests[0].RelatedEntity.Id);
        
        if (String.isBlank(responseData)) {
            responseData = 'There is no conversation.';
        }
        
        Response res = new Response();
        res.Prompt = responseData;
        return new List<Response>{ res };
    }
    
    // --- MAIN BUILDER METHODS ---

    public static String buildForContact(Id contactId) {
        if (contactId == null) return '';

        Integer scanMonths = Integer.valueOf(System.Label.AI_ScanTimeframe);
        Date scanDate = System.today().addMonths(-scanMonths);
        
        List<Task> tasks = [
            SELECT Id, Subject, Description, CreatedDate, Channel__c
            FROM Task
            WHERE WhoId = :contactId
            AND CreatedDate >= :scanDate
            AND Channel__c != null
            ORDER BY CreatedDate DESC
            LIMIT 50
        ];
        
        return buildConversationBlocks(tasks);
    }
    
    public static String buildForSelectedTasks(List<Task> selectedTasks) {
        return buildConversationBlocks(selectedTasks);
    }
    
    // --- UNIFIED BLOCK BUILDER (DRY Principle) ---
    
    private static String buildConversationBlocks(List<Task> tasks) {
        if (tasks == null || tasks.isEmpty()){
            return 'No tasks selected.';
        }

        // 1. Gather Task IDs that are specifically Emails to fetch their content
        Set<Id> emailTaskIds = new Set<Id>();
        for (Task t : tasks) {
            if (t.Channel__c == 'Email') {
                emailTaskIds.add(t.Id);
            }
        }

        // 2. Retrieve Email Bodies (from ContentDocument or Attachment)
        Map<Id, String> emailBodies = getEmailContent(emailTaskIds);
        List<String> blocks = new List<String>();

        // 3. Build the formatted text blocks
        for (Task t : tasks) {
            String createdDateStr = (t.CreatedDate != null) ? t.CreatedDate.format('yyyy-MM-dd HH:mm') : 'Unknown Date';
            String channel = String.isNotBlank(t.Channel__c) ? t.Channel__c : 'Unknown Channel';
            
            if (t.Channel__c == 'Email'){
                String subject = String.isNotBlank(t.Subject) ? t.Subject : 'No Subject';
                String body = emailBodies.containsKey(t.Id) ? emailBodies.get(t.Id) : 'No Email Body Found';
                
                blocks.add(createdDateStr + ' | ' + channel + '\n' + subject + '\n' + body);
            } else {
                String description = String.isNotBlank(t.Description) ? t.Description : 'No Description';
                
                blocks.add(createdDateStr + ' | ' + channel + '\n' + description);
            }
        }
        
        return String.join(blocks, '\n---\n');
    }

    // --- EMAIL CONTENT RETRIEVAL (Files & Legacy Attachments) ---

    private static Map<Id, String> getEmailContent(Set<Id> taskIds) {
        Map<Id, String> contentMap = new Map<Id, String>();
        if (taskIds.isEmpty()) return contentMap;

        // Step 1: Check Modern ContentDocuments (Files) First
        List<ContentDocumentLink> cdLinks = [
            SELECT LinkedEntityId, ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :taskIds
        ];

        if (!cdLinks.isEmpty()) {
            Map<Id, Id> taskIdToDocId = new Map<Id, Id>();
            for (ContentDocumentLink cdl : cdLinks) {
                taskIdToDocId.put(cdl.LinkedEntityId, cdl.ContentDocumentId);
            }

            List<ContentVersion> versions = [
                SELECT ContentDocumentId, VersionData 
                FROM ContentVersion 
                WHERE ContentDocumentId IN :taskIdToDocId.values() 
                AND IsLatest = true
            ];

            Map<Id, String> docIdToContent = new Map<Id, String>();
            for (ContentVersion cv : versions) {
                if (cv.VersionData != null) {
                    docIdToContent.put(cv.ContentDocumentId, cleanHtmlContent(cv.VersionData.toString()));
                }
            }

            // Map it back to the Task Id
            for (Id taskId : taskIdToDocId.keySet()) {
                Id docId = taskIdToDocId.get(taskId);
                if (docIdToContent.containsKey(docId)) {
                    contentMap.put(taskId, docIdToContent.get(docId));
                }
            }
        }

        // Step 2: Fallback to Legacy Attachments for Tasks not found in ContentDocuments
        Set<Id> taskIdsNeedingAttachments = new Set<Id>();
        for (Id taskId : taskIds) {
            if (!contentMap.containsKey(taskId)) {
                taskIdsNeedingAttachments.add(taskId);
            }
        }

        if (!taskIdsNeedingAttachments.isEmpty()) {
            List<Attachment> attachments = [
                SELECT ParentId, Body 
                FROM Attachment 
                WHERE ParentId IN :taskIdsNeedingAttachments
                ORDER BY CreatedDate DESC
            ];

            for (Attachment att : attachments) {
                // Only take the most recent attachment if there are multiple
                if (!contentMap.containsKey(att.ParentId) && att.Body != null) {
                    contentMap.put(att.ParentId, cleanHtmlContent(att.Body.toString()));
                }
            }
        }

        return contentMap;
    }

    // --- UTILITIES ---

    private static String cleanHtmlContent(String rawContent) {
        if (String.isBlank(rawContent)) return '';
        
        try {
            // 1. Remove <style> and <script> blocks entirely
            String cleaned = rawContent.replaceAll('(?is)<style.*?>.*?</style>', '');
            cleaned = cleaned.replaceAll('(?is)<script.*?>.*?</script>', '');
            
            // 2. Remove all remaining HTML tags
            cleaned = cleaned.stripHtmlTags();
            
            // 3. Decode HTML entities (converts &nbsp; to space, &amp; to &, etc.)
            cleaned = cleaned.unescapeHtml4();
            
            // 4. Compress extra whitespace (tabs, double spaces, newlines) into single spaces
            cleaned = cleaned.replaceAll('\\s+', ' ').trim();
            
            return cleaned;
        } catch (Exception e) {
            System.debug('Error parsing email body: ' + e.getMessage());
            return 'Error parsing content.';
        }
    }

    public static Contact getContactRecord(Id contactId) {
        if (contactId == null) return null;

        List<Contact> contacts = [
            SELECT Id, FirstName, LastName, Email, AccountId, Summarize_Tasks__c, Follow_up_Email__c,Country__r.Name,Language_Code__c,
                   Owner.Name, KAM_Profile__r.Name, Brand_Name__r.Name, Account.Profession__c,
                   Account.Favourite_Sport__c, Account.Hobbies__c, Account.Favourite_League__c,
                   Account.Favourite_Team__c, Account.Events_other_than_sports__c, Account.Competitors_used__c,
                   Account.Reason_for_Competitors_Used__c, Account.Preferred_Contact_Channel__c, Account.Preferred_Rewards__c
            FROM Contact 
            WHERE Id = :contactId
            LIMIT 1
        ];
        
        return contacts.isEmpty() ? null : contacts[0];
    }
}