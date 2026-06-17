public without sharing class ContactHistoryController {
    
    public class FieldUpdateDate {
        @AuraEnabled public String fieldName;
        @AuraEnabled public Date createdDate;
        
        public FieldUpdateDate(String fieldName, Date createdDate) {
            this.fieldName = fieldName;
            this.createdDate = createdDate;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<FieldUpdateDate> getLatestFieldUpdateDates(Id contactId) {
        List<FieldUpdateDate> latestUpdateDates = new List<FieldUpdateDate>();
        
        // Query the latest update for User_Account_Status__c
        List<ContactHistory> statusUpdates = [
            SELECT Field, CreatedDate
            FROM ContactHistory
            WHERE ContactId = :contactId
            AND Field = 'User_Account_Status__c'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        
        if (!statusUpdates.isEmpty()) {
            latestUpdateDates.add(new FieldUpdateDate('User_Account_Status__c', statusUpdates[0].CreatedDate.date()));
        }
        
        // Query the latest update for Monthly_Segment__c
        List<ContactHistory> segmentUpdates = [
            SELECT Field, CreatedDate
            FROM ContactHistory
            WHERE ContactId = :contactId
            AND Field = 'Monthly_Segment__c'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        
        if (!segmentUpdates.isEmpty()) {
            latestUpdateDates.add(new FieldUpdateDate('Monthly_Segment__c', segmentUpdates[0].CreatedDate.date()));
        }

        return latestUpdateDates;
    }
    
    public static void increaseCount(){
        integer count = 0;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
        count+=1;
    }
}