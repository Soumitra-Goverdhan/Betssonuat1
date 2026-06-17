import { LightningElement, api, wire, track } from 'lwc';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import { getRecord } from 'lightning/uiRecordApi';

import SURVEY_OBJECT from '@salesforce/schema/Survey__c';
import LANGUAGE_FIELD from '@salesforce/schema/Survey__c.Language__c';

import getFilteredAnswers from '@salesforce/apex/SurveyAnswers_Component_SVC.getFilteredAnswers';

export default class Lwc_SurveyAnswer extends LightningElement {

    @api recordId; // Survey__c Id from Flexipage

    @track surveyAnswers = [];
    @track columns = [
        { label: 'Question', fieldName: 'Question__c', type: 'text' },
        { label: 'Answer', fieldName: 'Answer__c', type: 'text' }
    ];

    selectedLanguage;
    languageOptions;

    // 1. Fetch Survey record to get default Language__c
    @wire(getRecord, {
        recordId: '$recordId',
        fields: [LANGUAGE_FIELD]
    })
    wiredSurvey({ data, error }) {
        if (data) {
            const lang = data.fields.Language__c.value;
            this.selectedLanguage = lang ? lang : 'EN';  // default EN
            this.tryLoadAnswers();
        }
        if (error) console.error(error);
    }

    // 2. Get object info
    @wire(getObjectInfo, { objectApiName: SURVEY_OBJECT })
    surveyInfo;

    // 3. Load Language__c picklist values
    @wire(getPicklistValues, {
        recordTypeId: '$surveyInfo.data.defaultRecordTypeId',
        fieldApiName: LANGUAGE_FIELD
    })
    wiredLanguages({ data, error }) {
        if (data) this.languageOptions = data.values;
        if (error) console.error(error);
    }

    // 4. Handle Language change manually
    handleLanguageChange(e) {
        this.selectedLanguage = e.detail.value;
        this.tryLoadAnswers();
    }

    // 5. Load answers ONLY when both recordId + selectedLanguage exist
    tryLoadAnswers() {
        if (this.recordId && this.selectedLanguage) {
            this.loadAnswers();
        }
    }

    // 6. Actual Apex call
    loadAnswers() {

        getFilteredAnswers({
            surveyId: this.recordId,
            languageCode: this.selectedLanguage
        })
            .then(res => {

                // Build a unified Answer__c field for datatable
                this.surveyAnswers = res.map(row => ({
                    ...row,
                    Answer__c:
                        row.Multi_Select_Answer__c ||
                        row.Long_Text_Answer__c ||
                        row.Decision__c ||
                        ''
                }));
            })
            .catch(err => console.error(err));
    }
}