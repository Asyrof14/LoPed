@extends('layouts.app')

@section('title', 'Create New Competition — LoPed')
@section('page', 'create')

@section('content')
    <div class="container">
        <div class="create-wrap">
            <h1 class="create-title">Create New Competition</h1>

            <div class="state hidden" id="create-auth-state"></div>

            <form class="create-form" id="create-form" novalidate>
                <div class="form-alert" id="create-alert" hidden></div>

                <div class="form-group">
                    <label class="form-label" for="judul">Title</label>
                    <input
                        class="form-input"
                        id="judul"
                        name="judul"
                        type="text"
                        placeholder="Title"
                        maxlength="200"
                        autocomplete="off"
                    >
                    <p class="field-error" data-error-for="judul"></p>
                </div>

                <div class="form-group">
                    <label class="form-label" for="deskripsi">Description</label>
                    <input
                        class="form-input"
                        id="deskripsi"
                        name="deskripsi"
                        type="text"
                        placeholder="Description"
                        autocomplete="off"
                    >
                    <p class="field-error" data-error-for="deskripsi"></p>
                </div>

                <div class="form-group">
                    <label class="form-label" for="kategori_id">Category</label>
                    <div class="select-wrap">
                        <select class="form-input is-placeholder" id="kategori_id" name="kategori_id">
                            <option value="" disabled selected>Category</option>
                        </select>
                        <span class="select-chevron" aria-hidden="true">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <polyline points="6 9 12 15 18 9"></polyline>
                            </svg>
                        </span>
                    </div>
                    <p class="field-error" data-error-for="kategori_id"></p>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label" for="tanggal_buka">Open</label>
                        <input
                            class="form-input date-input"
                            id="tanggal_buka"
                            name="tanggal_buka"
                            type="text"
                            placeholder="Select Date"
                            autocomplete="off"
                        >
                        <p class="field-error" data-error-for="tanggal_buka"></p>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="tanggal_tutup">Close</label>
                        <input
                            class="form-input date-input"
                            id="tanggal_tutup"
                            name="tanggal_tutup"
                            type="text"
                            placeholder="Select Date"
                            autocomplete="off"
                        >
                        <p class="field-error" data-error-for="tanggal_tutup"></p>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label" for="kuota">Quota</label>
                    <input
                        class="form-input"
                        id="kuota"
                        name="kuota"
                        type="text"
                        inputmode="numeric"
                        pattern="[0-9]*"
                        placeholder="Quota (blank if unlimited)"
                        autocomplete="off"
                    >
                    <p class="field-error" data-error-for="kuota"></p>
                </div>

                <button type="submit" class="btn btn-primary btn-submit" id="create-submit">
                    + Create New Competition
                </button>
            </form>
        </div>
    </div>
@endsection
