import {Component, inject} from '@angular/core';
import {toSignal} from '@angular/core/rxjs-interop';
import {ActivatedRoute} from '@angular/router';
import {map} from 'rxjs/operators';

@Component({
	selector: 'app-placeholder-page',
	standalone: true,
	template: `
		<div class="grid grid-cols-12 gap-4">
			<div class="col-span-12">
				<div class="card">
					<div class="font-semibold text-xl mb-4">{{ title() }}</div>
					<p>Page en cours de construction.</p>
				</div>
			</div>
		</div>
	`
})
export class PlaceholderPage {
	private readonly route = inject(ActivatedRoute);

	readonly title = toSignal(
		this.route.data.pipe(map((data) => (data['title'] as string) || (data['breadcrumb'] as string) || 'Page')),
		{initialValue: 'Page'}
	);
}
