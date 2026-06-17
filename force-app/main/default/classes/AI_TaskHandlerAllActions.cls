public class AI_TaskHandlerAllActions {
    public class Result{
       public String summary;
       public String email_draft;
       public AccountPreferences accPrefs;
    }
    
    public class AccountPreferences{
     public String Profession;
	 public String Favourite_Sport;
	 public String Hobbies;
	 public String Favourite_League;
	 public String Favourite_Team;
	 public String Events_other_than_sports;
	 public String Competitors_used;
	 public String Other_Competitor;
	 public String Reason_for_Competitors_Used;
    }
    
    @InvocableMethod(description='Process Task Conversations Automation' label='Runs SUMMARY, EMAIL, ACCOUNT updates from Task trigger')
    public static void scan(List<id> contactId){
        if (contactId == null || contactId.isEmpty()) return;
        String contentString = AI_ConversationContextBuilder.buildForContact(contactId[0]);
        Contact refContact = AI_ConversationContextBuilder.getContactRecord(contactId[0]);
        String promptResponse = AI_PromptExecutionService.invokePrompt('Task_Scanner', refContact, contentString);
        if(String.isNotBlank(promptResponse)){
            Result responseWrapper = (Result)JSON.deserialize(promptResponse,Result.class);
			Contact cToUpdate = new Contact(Id = contactId[0]);
            Boolean needsUpdate = false;

            if(String.isNotBlank(responseWrapper.summary)){
                 cToUpdate.Summarize_Tasks__c = responseWrapper.summary;
                needsUpdate = true;
            }
            if(String.isNotBlank(responseWrapper.email_draft)){
                 cToUpdate.Follow_up_Email__c = responseWrapper.email_draft;
                needsUpdate = true;
            }
            //if(String.isNotBlank(responseWrapper.accPrefs.Competitors_used)){
            //     cToUpdate.Follow_up_Email__c = responseWrapper.accPrefs.Competitors_used;
            //    needsUpdate = true;
           // }
            if (needsUpdate) {
                update cToUpdate;
            }
            //if (responseWrapper.accPrefs != null) {
                    //updateAccountFields(refContact, responseWrapper.accPrefs);
            //}
/*
            if (needsUpdate) {
                update cToUpdate;
            }
            
            if (String.isNotBlank(jsonResp)) {

                AccountPreferencesWrapper wrapper =
                    (AccountPreferencesWrapper) JSON.deserialize(jsonResp, AccountPreferencesWrapper.class);
                if (wrapper != null && wrapper.preferences != null) {
                    r.accountPrefs = wrapper.preferences;
                    updateAccountFields(refContact, r.accountPrefs);
                }
            } */
        }
        
    }
    
    private static void updateAccountFields(Contact conRef, AccountPreferences prefs) {

        if (conRef.AccountId == null || prefs == null) {return;}

        Account acc = [
            SELECT Id,
                   Profession__c,
                   Favourite_Sport__c,
                   Hobbies__c,
                   Favourite_League__c,
                   Favourite_Team__c,
                   Events_other_than_sports__c,
                   Competitors_used__c,
                   Other_Competitor__c,
                   Reason_for_Competitors_Used__c
            FROM Account
            WHERE Id = :conRef.AccountId
            LIMIT 1
        ];

        Boolean needsUpdate = false;

        // Picklist validation maps
        Map<String, String> allowedSports =
            getPicklistValuesMap('Account', 'Favourite_Sport__c');

        Map<String, String> allowedCompetitors =
            getPicklistValuesMap('Account', 'Competitors_used__c');

        /* ===== SIMPLE TEXT FIELDS ===== */

        if (acc.Profession__c == null && String.isNotBlank(prefs.Profession)) {
            acc.Profession__c = prefs.Profession;
            needsUpdate = true;
        }

        if (acc.Hobbies__c == null && String.isNotBlank(prefs.Hobbies)) {
            acc.Hobbies__c = prefs.Hobbies;
            needsUpdate = true;
        }

        if (acc.Favourite_League__c == null && String.isNotBlank(prefs.Favourite_League)) {
            acc.Favourite_League__c = prefs.Favourite_League;
            needsUpdate = true;
        }

        if (acc.Favourite_Team__c == null && String.isNotBlank(prefs.Favourite_Team)) {
            acc.Favourite_Team__c = prefs.Favourite_Team;
            needsUpdate = true;
        }

        if (acc.Events_other_than_sports__c == null &&
            String.isNotBlank(prefs.Events_other_than_sports)) {
            acc.Events_other_than_sports__c = prefs.Events_other_than_sports;
            needsUpdate = true;
        }

        if (acc.Other_Competitor__c == null &&
            String.isNotBlank(prefs.Other_Competitor)) {
            acc.Other_Competitor__c = prefs.Other_Competitor;
            needsUpdate = true;
        }

        /* ===== MULTI-SELECT PICKLISTS ===== */

        if (acc.Favourite_Sport__c == null &&
            String.isNotBlank(prefs.Favourite_Sport)) {

            String validated =
                validateMultiSelect(prefs.Favourite_Sport, allowedSports);

            if (String.isNotBlank(validated)) {
                acc.Favourite_Sport__c = validated;
                needsUpdate = true;
            }
        }

        if (acc.Competitors_used__c == null &&
            String.isNotBlank(prefs.Competitors_used)) {

            String validated =
                validateMultiSelect(prefs.Competitors_used, allowedCompetitors);

            if (String.isNotBlank(validated)) {
                acc.Competitors_used__c = validated;
                needsUpdate = true;
            }
        }

        /* ===== RESTRICTED ENUM FIELD ===== */

        if (acc.Reason_for_Competitors_Used__c == null &&
            String.isNotBlank(prefs.Reason_for_Competitors_Used)) {

            Set<String> validReasons =
                new Set<String>{ 'Product', 'Service', 'Value', 'Other' };

            String reason = prefs.Reason_for_Competitors_Used.trim().toUpperCase();

            if (validReasons.contains(reason)) {
                acc.Reason_for_Competitors_Used__c = reason.capitalize();
                needsUpdate = true;
            }
        }

        if (needsUpdate) {
            update acc;
        }
    }

    private static Map<String, String> getPicklistValuesMap(String objectName,String fieldName) {
        Map<String, String> values = new Map<String, String>();

        Schema.SObjectType sObj = Schema.getGlobalDescribe().get(objectName);
        if (sObj == null) return values;

        Map<String, Schema.SObjectField> fields =
            sObj.getDescribe().fields.getMap();

        if (!fields.containsKey(fieldName)) return values;

        for (Schema.PicklistEntry pe : fields.get(fieldName).getDescribe().getPicklistValues()) {

            if (pe.isActive()) {
                values.put(pe.getValue().toLowerCase(), pe.getValue());
            }
        }
        return values;
    }

    private static String validateMultiSelect(String input, Map<String, String> allowed) {
        List<String> valid = new List<String>();

        for (String val : input.split(';')) {
            String key = val.trim().toLowerCase();
            if (allowed.containsKey(key)) {
                valid.add(allowed.get(key));
            }
        }
        return String.join(valid, ';');
    }
}