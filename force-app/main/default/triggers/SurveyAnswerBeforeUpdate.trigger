trigger SurveyAnswerBeforeUpdate on SurveyAnswer__c (before update) {
    SurveyAnswers_SVC.populateQuestion(Trigger.new);

}