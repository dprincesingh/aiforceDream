import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getBoard from '@salesforce/apex/AccountHealthController.getBoard';
import createFollowUp from '@salesforce/apex/AccountHealthController.createFollowUp';

const STATUSES = ['At Risk', 'Watch', 'Healthy'];
const STATUS_CLASS = {
    'At Risk': 'slds-text-color_error slds-text-title_bold',
    Watch: 'slds-text-title_bold',
    Healthy: 'slds-text-color_success slds-text-title_bold'
};

const COLUMNS = [
    {
        label: 'Account',
        fieldName: 'url',
        type: 'url',
        typeAttributes: { label: { fieldName: 'name' } },
        initialWidth: 190
    },
    {
        label: 'Score',
        fieldName: 'score',
        type: 'number',
        initialWidth: 80,
        cellAttributes: { alignment: 'left' }
    },
    {
        label: 'Status',
        fieldName: 'status',
        initialWidth: 100,
        cellAttributes: { class: { fieldName: 'statusClass' } }
    },
    { label: 'Why', fieldName: 'reasons', wrapText: true },
    {
        type: 'button',
        initialWidth: 170,
        typeAttributes: { label: 'Create follow-up', name: 'follow_up' }
    }
];

export default class AccountHealthBoard extends LightningElement {
    columns = COLUMNS;
    rows = [];
    errorMessage;
    isLoading = false;

    connectedCallback() {
        this.loadBoard();
    }

    get tiles() {
        return STATUSES.map((label) => ({
            label,
            count: this.rows.filter((row) => row.status === label).length
        }));
    }

    async loadBoard() {
        this.isLoading = true;
        this.errorMessage = undefined;
        try {
            const data = await getBoard();
            this.rows = data
                .map((row) => ({
                    ...row,
                    url: `/${row.id}`,
                    statusClass: STATUS_CLASS[row.status]
                }))
                .sort((a, b) => a.score - b.score);
        } catch (error) {
            this.errorMessage = this.readError(error);
        } finally {
            this.isLoading = false;
        }
    }

    async handleRowAction(event) {
        const { id, name } = event.detail.row;
        this.isLoading = true;
        try {
            const message = await createFollowUp({
                accountId: id,
                subject: `Renewal Rescue: contact ${name}`
            });
            this.toast(name, message, 'success');
        } catch (error) {
            this.toast('Could not create the follow-up', this.readError(error), 'error');
        } finally {
            this.isLoading = false;
        }
    }

    readError(error) {
        return error?.body?.message ?? 'Something went wrong. Refresh and try again.';
    }

    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}