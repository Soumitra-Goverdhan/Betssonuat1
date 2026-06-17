import { LightningElement, wire, track, api } from 'lwc';
import { getRecord,getFieldValue } from 'lightning/uiRecordApi';
import USER_ACCOUNT_STATUS from '@salesforce/schema/Contact.User_Account_Status__c';
import MONTHLY_SEGMENT from '@salesforce/schema/Contact.Monthly_Segment__c';
import ACCEPT_PERSONAL_CONTACT from '@salesforce/schema/Contact.Accept_Personal_Contact__c';
import STATUS_UPDATE_DATE from '@salesforce/schema/Contact.Status_Update_Date__c';
import ACCEPT_EMAIL_OFFERS from '@salesforce/schema/Contact.Accept_Email_Offers__c';
import ACCEPT_TELESALES_OFFERS from '@salesforce/schema/Contact.Accept_Telesales_Offers__c';
import ACCEPT_SMS_OFFERS from '@salesforce/schema/Contact.Accept_SMS_Offers__c';
import getLatestFieldUpdateDates from '@salesforce/apex/ContactHistoryController.getLatestFieldUpdateDates';

const fields  = [ MONTHLY_SEGMENT, STATUS_UPDATE_DATE];



export default class ContactStatusBarLWC extends LightningElement {
    @api recordId;

    monthlySegment;
    userAccountStatus;
    statusUpdateDate;
    acceptPersonalContact;
    preferredContactChannel;
    exclusiveContactChannel;
    acceptemailoffer ='';
    acceptPhoneOffer='';
    acceptSMSoffer='';
    preferences = [];
    statusUpdateDate;
    segmentUpdateDate;

    @wire(getRecord, { 
        recordId: '$recordId', 
        fields: [
            MONTHLY_SEGMENT,
            USER_ACCOUNT_STATUS,
            STATUS_UPDATE_DATE,
            ACCEPT_PERSONAL_CONTACT,
            ACCEPT_EMAIL_OFFERS, ACCEPT_TELESALES_OFFERS, ACCEPT_SMS_OFFERS
        ] 
    })wiredContact({ error, data }) {
        if (data) {
            this.monthlySegment = data.fields.Monthly_Segment__c.value;
            this.userAccountStatus = data.fields.User_Account_Status__c.value;
            this.statusUpdateDate = data.fields.Status_Update_Date__c.value;
            this.acceptPersonalContact = data.fields.Accept_Personal_Contact__c.value;
            this.acceptemailoffer = data.fields.Accept_Email_Offers__c.value;
            this.acceptPhoneOffer = data.fields.Accept_Telesales_Offers__c.value;
            this.acceptSMSoffer = data.fields.Accept_SMS_Offers__c.value;
            //this.preferredContactChannel = data.fields.Preferred_Contact_Channel__c.value;
            //this.exclusiveContactChannel = data.fields.Contact_Channel_Exclusive__c.value;
            this.fetchLatestHistoryDates();
        } else if (error) {
            console.error('Error retrieving Contact data:', error);
        }
    }

    get monthlySegmentClass() {
        return (this.monthlySegment === 'VIP_KEYACCOUNT' || this.monthlySegment === 'VIP_DIAMOND') ? 'green-status' : this.monthlySegment === 'VIP' ? 'orange-status' : 'red-status';
    }

    get accountStatusClass() {
        return (this.userAccountStatus === 'ACTIVE' || this.userAccountStatus === 'Active') ? 'green-status' : this.userAccountStatus === 'ExceedNumberOfFailedLogins' ? 'orange-status' : 'red-status';
    }

    get contactMethodsDisplay() {
        const preferences = [];

        if (this.acceptemailoffer) {
            preferences.push('Email');
        }
        if (this.acceptPhoneOffer) {
            preferences.push('Phone');
        }
        if (this.acceptSMSoffer) {
            preferences.push('SMS');
        }

        return preferences.length > 0 ? preferences.join(', ') : '';
    }

    get contactStatusMessage() {
        return this.contactMethodsDisplay ? 'Accepts Personal Contact' : 'Unconfirmed Personal Contact';
    }
    get contactMethodClass() {
        return this.contactMethodsDisplay ? 'green-status' : 'red-status';  
    }

    fetchLatestHistoryDates() {
        getLatestFieldUpdateDates({ contactId: this.recordId })
            .then(result => {
                result.forEach(update => {
                    if (update.fieldName === 'User_Account_Status__c') {
                        this.statusUpdateDate = update.createdDate;
                    } else if (update.fieldName === 'Monthly_Segment__c') {
                        this.segmentUpdateDate = update.createdDate;
                    }
                });
            })
            .catch(error => {
                console.error('Error fetching latest field update dates:', error);
            });
    }

    get statusUpdateDateDisplay() {
        return this.statusUpdateDate ? `Updated on ${this.statusUpdateDate}` : 'No recent updates';
    }

    get segmentUpdateDateDisplay() {
        return this.segmentUpdateDate ? `Updated on ${this.segmentUpdateDate}` : 'No recent updates';
    }

}