public class SurveyAnswers_SVC {
    public static void populateQuestion(List<SurveyAnswer__c> answers) {
        
        // Collect all Question Numbers (Decimal)
        Set<Decimal> questionNumbers = new Set<Decimal>();
        for (SurveyAnswer__c answer : answers) {
            if (answer.Question_Number__c != null) {
                questionNumbers.add(answer.Question_Number__c);
            }
        }
        
        if (questionNumbers.isEmpty()) {
            return;
        }
        
        // Query Survey Translation records
        Map<Decimal, Survey_Translation__c> translationMap = new Map<Decimal, Survey_Translation__c>();
        for (Survey_Translation__c translation : [SELECT Id, Question_Number__c, Question__c FROM Survey_Translation__c WHERE Question_Number__c IN :questionNumbers])
        {
            translationMap.put(translation.Question_Number__c, translation);
        }
        
        // Populate Question__c on SurveyAnswer
        for (SurveyAnswer__c answer : answers) {
            Decimal qNum = answer.Question_Number__c;
            if (qNum != null && translationMap.containsKey(qNum)) {
                answer.Question__c = translationMap.get(qNum).Question__c;
            }
        }
    }
}