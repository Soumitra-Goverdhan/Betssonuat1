import { LightningElement,track,wire } from 'lwc';
import Id from '@salesforce/user/Id';
import getToDoContactList from '@salesforce/apex/BetssonPVIPController.getToDoContactList';
import getDoneContactList from '@salesforce/apex/BetssonPVIPController.getDoneContactList';
import updateContactOwners from '@salesforce/apex/BetssonPVIPController.updateContactOwners';

import CONTACT_OBJECT from "@salesforce/schema/Contact";
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { RefreshEvent } from 'lightning/refresh';
import { getRecord, notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import { gql, graphql, refreshGraphQL } from 'lightning/uiGraphQLApi';
const PAGE_SIZE = 25; // Number of records per page

const columnsNewPVIPs = [
    { label: 'Name', fieldName: 'Customer_Full_Name__c'},
    { label: 'Monthly Segment', fieldName: 'Monthly_Segment__c'},
    { label: 'Brand Name', fieldName: 'BrandName__c' },
    { label: 'PVIP Assignment Date', fieldName: 'PVIP_Assignment_Date__c', type: 'date' ,
    typeAttributes: {  
        day: '2-digit',  
        month: '2-digit',  
        year: 'numeric',  
        hour: '2-digit',  
        minute: '2-digit',  
        second: '2-digit',  
        hour12: true}},
   // { label: 'PVIP Steps Completed', fieldName: 'PVIP_Steps_Completed__c', type: 'date',
   // typeAttributes:{year:'numeric',month:'2-digit',day:'2-digit'}},
   {
    type: "button", label: 'View', initialWidth: 100, typeAttributes: {
        label: 'View',
        name: 'View',
        title: 'View',
        disabled: false,
        value: 'view',
        iconPosition: 'left',
        iconName:'utility:preview',
        variant:'Brand'
    }
},
    {
        type: "button", label: 'Action', initialWidth: 100, typeAttributes: {
            label: 'Review',
            name: 'Review',
            title: 'Review',
            disabled: false,
            value: 'Review',
            variant:'Brand'
        }
    }
];

const columnsReviewedPVIPs = [
    { label: 'Name', fieldName: 'Customer_Full_Name__c'},
    { label: 'Monthly Segment', fieldName: 'Monthly_Segment__c'},
    { label: 'Brand Name', fieldName: 'BrandName__c' },
    /*{ label: 'PVIP Assignment Date', fieldName: 'PVIP_Assignment_Date__c', type: 'date' ,
    typeAttributes: {  
        day: '2-digit',  
        month: '2-digit',  
        year: 'numeric',  
        hour: '2-digit',  
        minute: '2-digit',  
        second: '2-digit',  
        hour12: true}},*/
    { label: 'PVIP Steps Completed Date', fieldName: 'PVIP_Steps_Completed_Date__c', type: 'date',
    typeAttributes: {  
        day: '2-digit',  
        month: '2-digit',  
        year: 'numeric',  
        hour: '2-digit',  
        minute: '2-digit',  
        second: '2-digit',  
        hour12: true}}, 
    {
        type: "button", label: 'View', initialWidth: 100, typeAttributes: {
            label: 'View',
            name: 'View',
            title: 'View',
            disabled: false,
            value: 'view',
            iconPosition: 'left',
            iconName:'utility:preview',
            variant:'Brand'
        }
    }
];



export default class PotentialVIPsParentCMP extends NavigationMixin(LightningElement) {
    @track userId = Id; 
    @track kamID = '';
    error
    columnsNewPVIPs = columnsNewPVIPs;
    columnsReviewedPVIPs = columnsReviewedPVIPs;  
    @track wiredContactsResult; // Store wire response
    @track wiredContactsResult1; // Store wire response
    isOpen = false;
    isOpen1 = false;
    recId = '';
    @track contacts1 = [];    // To store fetched contacts
    @track contacts2 = [];    // To store fetched contacts
    //@track selectedRows = []; // To store selected rows
   @track selectedContacts = []; // Stores selected contact IDs
   @track selectedRecords = []; 
    @track disableMassUpdate = true; // Disable button initially
    displayString='';
    @track paginatedContacts = []; // Holds the current page data
    @track pageNumber = 1;
    @track totalPages = 1;

    //@wire(getToDoContactList, { userId: '$userId' })
    // contacts1;
 /*   @wire(getToDoContactList, { userId: '$userId' })
wiredContacts({ error, data }) {
    if (data) {
        this.contacts1 = data; // Store full data
        this.pageNumber = 1; // Reset pagination on new data
        this.updatePagination(); // Update displayed data
    } else if (error) {
        console.error('Error fetching contacts:', error);
    }
} */
    
@wire(getToDoContactList, { userId: '$userId' })
wiredContacts(result) {
    this.wiredContactsResult = result; // Store for refreshApex
    if (result.data) {
        this.contacts1 = result.data; // Store full data
        this.pageNumber = 1; // Reset pagination on new data
        this.updatePagination(); // Update displayed data
    } else if (result.error) {
        console.error('Error fetching contacts:', result.error);
    }
}
//    @wire(getDoneContactList, { userId: '$userId' })
 //   contacts2;

 /*@wire(getDoneContactList, { userId: '$userId' })
 wiredContacts2({ error, data }) {
     if (data) {
         this.contacts2 = data; // Store full data
     } else if (error) {
         console.error('Error fetching contacts:', error);
     }
 } */

     @wire(getDoneContactList, { userId: '$userId' })
     wiredContacts2(result) {
    this.wiredContactsResult1 = result; // Store for refreshApex
    if (result.data) {
        this.contacts2 = result.data; // Store full data
    } else if (result.error) {
        console.error('Error fetching contacts:', result.error);
    }
}

    get isFirstPage() {
        return this.pageNumber === 1;
    }

    get isLastPage() {
        return this.pageNumber === this.totalPages;
    }

    updatePagination() {
        if (!this.contacts1 || this.contacts1.length === 0) {
            this.paginatedContacts = [];
            this.totalPages = 1;
            return;
        }
    
        this.totalPages = Math.ceil(this.contacts1.length / PAGE_SIZE);
        const start = (this.pageNumber - 1) * PAGE_SIZE;
        const end = start + PAGE_SIZE;
    
        this.paginatedContacts = this.contacts1.slice(start, end);
    }

    handlePrevious() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.updatePagination();
        }
    }
    
    handleNext() {
        if (this.pageNumber < this.totalPages) {
            this.pageNumber++;
            this.updatePagination();
        }
    }

    callRowAction(event) {
        const recId = event.detail.row.Id;
        console.log('recId'+recId);
        const actionName = event.detail.action.name;
        if (actionName === 'Review') {
            this.isOpen = true;
            this.recId = event.detail.row.Id;
    }
    else if (actionName === 'View') {
        this.handleAction(recId, 'view');
    }
}

    // Handle row selection
    handleRowSelection(event) {
     /*   this.selectedContacts = event.detail.selectedRows.map(row => row.Id);
        console.log('Selected Contact IDs:', this.selectedContacts);
        alert(this.selectedRows.length);*/
        this.selectedRows = event.detail.selectedRows;
        console.log('Selected Rows:', this.selectedRows);
        this.selectedRecords = this.selectedRows;
//alert(this.selectedRows);
        // Enable button if at least one row is selected
        //this.disableMassUpdate = this.selectedRows.length === 0; 
    }

    
    async savePVIPs() {
        console.log('kamid'+this.kamID);
        if (!this.kamID || !this.selectedRows || this.selectedRows.length === 0) {
            this.showToast('Error', 'Please select a User and at least one Contact.', 'error');
            return;
        }

        try {
            await updateContactOwners({ contactList: this.selectedRows, userId: this.kamID });
            this.showToast('Success', 'Contact owners updated successfully!', 'success');
            this.selectedRows = []; // Clear selection after update
            await refreshApex(this.wiredContactsResult);
            await refreshApex(this.wiredContactsResult2);
            this.updatePagination(); // Ensure the UI refreshes properly

            this.isOpen1 = false;
        } catch (error) {
            console.error('Error updating contacts:', error);
            this.showToast('Error', 'Failed to update contact owner. You may not have the necessary permission.', 'error');
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    openMassUpdateModal(event){
        if (this.selectedRecords.length === 0) {
            this.showToast('Warning', 'No records selected for update.', 'warning');
            return;
        }
        this.isOpen1 = true;
        if(this.selectedRecords.length !== 0){
            this.displayString= 'No Record Selected'
        }
        
    }

async handleChange(event) {
    console.log(event.detail.recordId);
    if(event.detail.recordId !== undefined){
    this.userId = event.detail.recordId;
    
    await refreshApex(this.contacts1);
    await refreshApex(this.contacts2);
    console.log('after getDoneContactList'+this.contacts1);
    console.log('after getDoneContactList'+this.contacts2);
   }
        
    }


    async handleChange1(event) {
    console.log(event.detail.recordId);
    if(event.detail.recordId !== undefined){
    this.kamID = event.detail.recordId;
    }
    }

handleAction(recordId, mode) {
    this[NavigationMixin.Navigate]({
        type: 'standard__recordPage',
        attributes: {
            recordId: recordId,
            objectApiName: 'Contact',
            actionName: mode
        }
    })
}

handleError() {
    console.log('Inside onError event record-edit-form');
    const event = new ShowToastEvent({
        title: 'Toast Error',
        message: 'Some unexpected error',
        variant: 'error',
        mode: 'dismissable'
    });
    this.dispatchEvent(event);
}

showModal() {
    this.isOpen = true;
 }

 hideModal() {
     this.isOpen = false;
 }
 
 hideModal1() {
    this.isOpen1 = false;
}
 /*refreshData(){
    return refreshApex(this.contacts);
}*/

async savenSubmit(event) {
    event.preventDefault();
    const fields = event.detail.fields;
    let allchecked = true;
    const inputFields = this.template.querySelectorAll('lightning-input-field');
    if (inputFields) {
        inputFields.forEach(field => {
            if(field.name === "chkbox1" && field.value == false) {
                allchecked = false;
            }
            if(field.name === "chkbox2" && field.value == false) {
                allchecked = false;
            }
            if(field.name === "chkbox3" && field.value == false) {
                allchecked = false;
            }
            if(field.name === "chkbox4" && field.value == false) { 
                allchecked = false;
            }
        });
    }   

    if(allchecked){ 
        this.template.querySelector('lightning-record-edit-form').submit(fields);
        const event = new ShowToastEvent({
            title: 'Success',
            message: 'Response Saved Successfully',
            variant: 'success',
            mode: 'dismissable'
        });
        this.dispatchEvent(event);
        this.isOpen = false;
        
        if(this.userId == Id){
        setTimeout(() => {
            window.location.reload();
        }, 1000); // Adjust the delay as needed
        }
        await refreshApex(this.wiredContactsResult);
        await refreshApex(this.wiredContactsResult2);
        this.updatePagination(); // Ensure the UI refreshes properly
    }
    else{ 
    this.isOpen = true;
    const event1 = new ShowToastEvent({
        title: 'Pending Work',
        message: 'Please complete all four checkboxes before submitting',
        variant: 'error',
        mode: 'dismissable'
    });
    this.dispatchEvent(event1);
  }
 }
}
//this.dispatchEvent(new RefreshEvent()); 3 lines from here were working
//await refreshGraphQL(this.contacts1);
//await refreshGraphQL(this.contacts2); 
//await refreshGraphQL([...this.contacts1,...this.contacts2]);
//await notifyRecordUpdateAvailable(this.contacts1);
//await notifyRecordUpdateAvailable(this.contacts2);
// Display fresh data in the datatable
//await refreshApex(this.contacts1);
//await refreshApex(this.contacts2);