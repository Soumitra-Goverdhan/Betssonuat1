public with sharing class SurveyAnswers_Component_SVC {
   


    // Fetch Survey Answers filtered by AnswerType + Country Code
    @AuraEnabled(cacheable=true)
    public static List<SurveyAnswer__c> getFilteredAnswers( String surveyId ,String languageCode) {
        return [SELECT Id, Question_Number__c,Question__c,Answer_Type__c,Language__c,Multi_Select_Answer__c,Long_Text_Answer__c,Decision__c FROM SurveyAnswer__c
            WHERE Survey__c =:surveyId AND Language__c = :languageCode
            ORDER BY Question_Number__c
        ];
    }
}