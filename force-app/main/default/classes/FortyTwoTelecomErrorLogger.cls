public without sharing class FortyTwoTelecomErrorLogger {
    
    public static void logError(String code, String message, String externalId, String recordId) {
        Error_Log__c err = new Error_Log__c(
            Error_Code__c = code,
            Error_Message__c = message.left(255), // Truncate to avoid DML exceptions
            External_ID__c = externalId,
            Record_ID__c = recordId,
            Timestamp__c = System.now()
        );
        
        // Use Database.insert with allOrNone = false for logs
        Database.insert(err, false);
    }
}