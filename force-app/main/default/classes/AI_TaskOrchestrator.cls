public class AI_TaskOrchestrator {

    public enum Mode { AUTOMATION, AGENT }
    public enum Action { SUMMARY, EMAIL, ACCOUNT }

    public class Result {
        public String summary;
        public String email;
        public AccountPreferences accountPrefs;
    }

    // Root JSON wrapper
    public class AccountPreferencesWrapper {
        public AccountPreferences preferences;
    }

    // Preferences payload 
    public class AccountPreferences {
        public String Profession;
        public String Favourite_Sport;
        public String Hobbies;
        public String Favourite_Team;
        public String Preferred_Contact_Channel;
		public String Preferred_Rewards;
        public String Events_other_than_sports;
        public String Competitors_used;
        public String Reason_for_Competitors_Used;
    }


    public static Result execute(Id contactId, Set<Action> actions, Mode whichMode) {

        Result r = new Result();

        if (contactId == null || actions == null || actions.isEmpty()) {
            return r;
        }

        String conversation = AI_ConversationContextBuilder.buildForContact(contactId);
        Contact refContact = AI_ConversationContextBuilder.getContactRecord(contactId);
        AI_Settings__c settings = AI_Settings__c.getInstance();
        Boolean executeSummary = settings != null && settings.Execute_Summary__c;
        Boolean followUpEmail = settings != null && settings.Execute_Followup_Email__c;
        Boolean accountPrefs = settings != null && settings.Execute_Customer_Preferences__c;
        /*  SUMMARY  */
        if (actions.contains(Action.SUMMARY) && executeSummary) {
            r.summary = AI_PromptExecutionService.invokePrompt(
                'Tasks_Summary',
                refContact,
                conversation
            );
        }

        //  EMAIL  
        if (actions.contains(Action.EMAIL) && followUpEmail) {
            r.email = AI_PromptExecutionService.invokePrompt(
                'Email_Draft',
                refContact,
                conversation
            );
        } 
   
        /*  ACCOUNT PREFERENCES  */
        if (actions.contains(Action.ACCOUNT) && accountPrefs) {
            String picklistContext = buildPicklistContext();
            String jsonResp = AI_PromptExecutionService.invokePrompt(
                'Account_Preferences',
                refContact,
                conversation + '\n\n' + picklistContext
            );

            if (String.isNotBlank(jsonResp)) {
                AccountPreferencesWrapper wrapper =
                    (AccountPreferencesWrapper) JSON.deserialize(
                        jsonResp,
                        AccountPreferencesWrapper.class
                    );

                if (wrapper != null && wrapper.preferences != null) {
                    r.accountPrefs = wrapper.preferences;
                    updateAccountFields(refContact, r.accountPrefs);
                }
            }
        }

        /*  CONTACT UPDATE (AUTOMATION ONLY)  */
        if (whichMode == Mode.AUTOMATION) {

            Contact cToUpdate = new Contact(Id = contactId);
            Boolean needsUpdate = false;

            if (String.isNotBlank(r.summary)) {
                cToUpdate.Summarize_Tasks__c = r.summary;
                needsUpdate = true;
            }

            if (String.isNotBlank(r.email)) {
                cToUpdate.Follow_up_Email__c = r.email;
                needsUpdate = true;
            }

            if (needsUpdate) {
                update cToUpdate;
            }
        }

        return r;
    }

    /* ================= ACCOUNT UPDATE ================= */

    private static void updateAccountFields(Contact conRef, AccountPreferences prefs) {

        if (conRef.AccountId == null || prefs == null) {return;}

        Account acc = [
            SELECT Id,
                   Profession__c,
                   Favourite_Sport__c,
                   Hobbies__c,
                   Favourite_Team__c,
                   Events_other_than_sports__c,
                   Competitors_used__c,
                   Reason_for_Competitors_Used__c,
                   Preferred_Contact_Channel__c, 
                   Preferred_Rewards__c
            FROM Account
            WHERE Id = :conRef.AccountId
            LIMIT 1
        ];

        Boolean needsUpdate = false;

        // Picklist validation maps
        Map<String, String> allowedSports = getPicklistValuesMap('Account', 'Favourite_Sport__c');
        Map<String, String> allowedCompetitors = getPicklistValuesMap('Account', 'Competitors_used__c');
        Map<String, String> preferredContactChannels = getPicklistValuesMap('Account', 'Preferred_Contact_Channel__c');
    	Map<String, String> reasonForComp   = getPicklistValuesMap('Account', 'Reason_for_Competitors_Used__c');

        /* ===== SIMPLE TEXT FIELDS ===== */

        if (acc.Profession__c == null && String.isNotBlank(prefs.Profession)) {
            acc.Profession__c = prefs.Profession;
            needsUpdate = true;
        }

        if (acc.Hobbies__c == null && String.isNotBlank(prefs.Hobbies)) {
            acc.Hobbies__c = prefs.Hobbies;
            needsUpdate = true;
        }

        if (acc.Preferred_Rewards__c == null && String.isNotBlank(prefs.Preferred_Rewards)) {
            acc.Preferred_Rewards__c = prefs.Preferred_Rewards;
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

        /* ===== MULTI-SELECT PICKLISTS ===== */
        if (acc.Preferred_Contact_Channel__c == null &&
            String.isNotBlank(prefs.Preferred_Contact_Channel)) {

            String validated =
                validateMultiSelect(prefs.Preferred_Contact_Channel, preferredContactChannels);

            if (String.isNotBlank(validated)) {
                acc.Preferred_Contact_Channel__c = validated;
                needsUpdate = true;
            }
        }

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

            String validated = validateMultiSelect(prefs.Reason_for_Competitors_Used, reasonForComp);

            if (String.isNotBlank(validated)) {
                acc.Reason_for_Competitors_Used__c = validated;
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
    
    private static String buildPicklistContext() {

    Map<String, String> sports    = getPicklistValuesMap('Account', 'Favourite_Sport__c');
    Map<String, String> channels  = getPicklistValuesMap('Account', 'Preferred_Contact_Channel__c');
    Map<String, String> competitors = getPicklistValuesMap('Account', 'Competitors_used__c');
    Map<String, String> reasons   = getPicklistValuesMap('Account', 'Reason_for_Competitors_Used__c');

    return  'Below are the multi-select picklist values for the respective fields' + '\n' +
			'Favourite_Sport allowed values: '           + String.join(new List<String>(sports.values()),       '; ') + '\n' +
            'Preferred_Contact_Channel allowed values: ' + String.join(new List<String>(channels.values()),     '; ') + '\n' +
            'Competitors_used allowed values: '          + String.join(new List<String>(competitors.values()),  '; ') + '\n' +
            'Reason_for_Competitors_Used allowed values: '+ String.join(new List<String>(reasons.values()),    '; ');
    }
        
}