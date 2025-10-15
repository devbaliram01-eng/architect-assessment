import { LightningElement, api, track } from 'lwc';
import getNearbyFacilities from '@salesforce/apex/FacilityLocatorController1.getNearbyFacilities';

export default class DistanceRadiusComponent extends LightningElement {
    @api recordId; // Current Account Id
    @track radius ; // default radius in miles
    @track nearbyFacilities = [];
    @track error;

    // Datatable columns
    columns = [
        { label: 'Facility Name', fieldName: 'Name', type: 'text' },
        { label: 'Distance (mi)', fieldName: 'Distance__c', type: 'number' }
    ];

    handleRadiusChange(event) {
        this.radius = parseFloat(event.target.value);
         console.log('Radius changed to: ' + this.radius);
        console.log('RecordIDis: ' + this.recordId);
       
    }
    

    findFacilities() {
        if(!this.recordId || !this.radius) {
            this.error = 'Record Id or radius is missing.';
            return;
        }

        getNearbyFacilities({ facilityId: this.recordId, distanceInMiles: this.radius })
            .then(result => {
                this.nearbyFacilities = result;
                this.error = undefined;
            })
            .catch(error => {
                this.error = error.body ? error.body.message : error.message;
                this.nearbyFacilities = [];
            });
    }
}