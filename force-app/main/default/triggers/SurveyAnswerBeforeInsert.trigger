trigger SurveyAnswerBeforeInsert on SurveyAnswer__c (before insert) {
    SurveyAnswers_SVC.populateQuestion(Trigger.new);
}